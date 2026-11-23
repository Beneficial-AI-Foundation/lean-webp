#!/usr/bin/env python3
"""Playground server for the verified WebP lossless decoder.

The decoder runs SERVER-SIDE: this wraps the real `webp-verify` binary. It is not
a WebAssembly build and not a simulation — an uploaded file is handed to the same
binary a reviewer runs locally, and what the page shows is that binary's verdict.

The wrapper itself is unproved, untrusted glue. Pillow is
used only to turn the decoder's RGBA output into a PNG the browser can display;
the pixels are the decoder's, not Pillow's.

Bind is localhost-only. Run:  python3 playground/server.py [port]
Then open http://localhost:8017/
"""
import base64
import io
import json
import subprocess
import sys
import tempfile
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

ROOT = Path(__file__).resolve().parent
REPO = ROOT.parent
VERIFY = REPO / ".lake" / "build" / "bin" / "webp-verify"
# libwebp's own decoder, used only for the side-by-side comparison. Optional:
# if it is not built, the page simply shows our result alone.
DWEBP = REPO / "tools" / "libwebp-1.3.2-src" / "examples" / "dwebp"
MAX_UPLOAD = 8 * 1024 * 1024    # refuse anything absurd before it reaches the binary

try:
    from PIL import Image
except ImportError:
    Image = None


def read_pam(data: bytes):
    """Parse the binary PAM the decoder emits into (width, height, rgba bytes)."""
    end = data.index(b"ENDHDR\n") + 7
    hdr = {}
    for line in data[:end].split(b"\n")[1:]:
        parts = line.split()
        if len(parts) == 2 and parts[1].isdigit():
            hdr[parts[0].decode()] = int(parts[1])
    w, h, depth = hdr["WIDTH"], hdr["HEIGHT"], hdr["DEPTH"]
    px = data[end:end + w * h * depth]
    if depth == 4:
        return w, h, px
    raise ValueError(f"unexpected PAM depth {depth}")


def to_png(w: int, h: int, rgba: bytes) -> str:
    """Base64 PNG for the browser. Pillow encodes; it never decodes WebP."""
    img = Image.frombytes("RGBA", (w, h), rgba)
    buf = io.BytesIO()
    img.save(buf, format="PNG")
    return base64.b64encode(buf.getvalue()).decode()


def reference_decode(src: Path, tmp: Path):
    """Decode the same file with libwebp, for the side-by-side comparison.

    Returns (rgba, width, height) or None if libwebp is not built or refuses it.
    """
    if not DWEBP.exists():
        return None
    out = tmp / "ref.pam"
    res = subprocess.run([str(DWEBP), "-quiet", "-pam", str(src), "-o", str(out)],
                         capture_output=True, timeout=30)
    if res.returncode != 0 or not out.exists():
        return None
    try:
        w, h, rgba = read_pam(out.read_bytes())
        return rgba, w, h
    except Exception:
        return None


def decode(data: bytes) -> dict:
    """Run the verified binary on `data` and report what it did."""
    if not VERIFY.exists():
        return {"ok": False, "tag": "setup", "message": "run `lake build` first"}
    with tempfile.TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        src = tmp / "in.webp"
        src.write_bytes(data)
        out = tmp / "out.pam"
        start = time.monotonic()
        res = subprocess.run(
            [str(VERIFY), "decode", str(src), "-o", str(out)],
            capture_output=True, text=True, timeout=30)
        ms = (time.monotonic() - start) * 1000.0

        if res.returncode == 0 and out.exists():
            result = {"ok": True, "ms": round(ms, 1), "exit": 0,
                      "bytes": len(data)}
            try:
                w, h, rgba = read_pam(out.read_bytes())
                result["width"], result["height"] = w, h
                if Image is not None:
                    result["png"] = to_png(w, h, rgba)
                    ref = reference_decode(src, tmp)
                    if ref is not None:
                        ref_rgba, rw, rh = ref
                        result["ref_png"] = to_png(rw, rh, ref_rgba)
                        result["identical"] = (ref_rgba == rgba
                                               and (rw, rh) == (w, h))
            except Exception as e:
                # Decoding succeeded; only the display encoding failed.
                result["render_error"] = str(e)
            return result

        # Refused. The binary prints "REJECT  <tag>: <message>".
        tag, message = "error", res.stdout.strip() or res.stderr.strip()
        for line in res.stdout.splitlines():
            line = line.strip()
            if line.startswith("REJECT"):
                rest = line[len("REJECT"):].strip()
                tag, _, message = rest.partition(":")
                tag, message = tag.strip(), message.strip()
                break
        return {"ok": False, "tag": tag, "message": message,
                "exit": res.returncode, "ms": round(ms, 1), "bytes": len(data)}


class Handler(BaseHTTPRequestHandler):
    def _send(self, code, body, ctype="application/json"):
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        path = self.path.split("?", 1)[0]
        if path == "/":
            path = "/index.html"
        # Serve only index.html and files under samples/ — nothing else.
        if path == "/index.html":
            f = ROOT / "index.html"
            self._send(200, f.read_bytes(), "text/html; charset=utf-8")
        elif path.startswith("/samples/") and "/.." not in path:
            f = ROOT / path.lstrip("/")
            if f.exists() and f.is_file():
                self._send(200, f.read_bytes(), "application/octet-stream")
            else:
                self._send(404, b"not found", "text/plain")
        else:
            self._send(404, b"not found", "text/plain")

    def do_POST(self):
        if self.path != "/decode":
            self._send(404, b"not found", "text/plain")
            return
        length = int(self.headers.get("Content-Length", 0))
        if length <= 0 or length > MAX_UPLOAD:
            self._send(413, json.dumps(
                {"ok": False, "tag": "tooBig",
                 "message": f"upload must be 1..{MAX_UPLOAD} bytes"}).encode())
            return
        data = self.rfile.read(length)
        try:
            result = decode(data)
        except subprocess.TimeoutExpired:
            result = {"ok": False, "tag": "timeout",
                      "message": "decoder did not finish within 30s"}
        self._send(200, json.dumps(result).encode())

    def log_message(self, *args):
        pass    # quiet


def main():
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8017
    if Image is None:
        print("note: Pillow not found; refusals still work, decoded images won't render")
    srv = ThreadingHTTPServer(("127.0.0.1", port), Handler)
    print(f"playground on http://localhost:{port}/  (decoder: {VERIFY})")
    print("the decoder runs server-side; this is the real binary, not a simulation")
    try:
        srv.serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
