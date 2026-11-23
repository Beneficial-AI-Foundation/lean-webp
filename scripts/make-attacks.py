#!/usr/bin/env python3
"""Generate the attack corpus: malformed WebP lossless files that must be refused.

Each file is written with the refusal this decoder is expected to give, and
scripts/check-attacks.py asserts both that it is refused AND that the reason is
the intended one. A file refused for an incidental reason (truncation, say) when
it was meant to test oversubscription is a silent gap, so the reason is checked,
not just the exit code.

These files test that malformed prefix codes are REFUSED, and for the right
reason -- most importantly, that over-subscribed codes (the CVE-2023-4863 bug
class) are rejected by the Kraft check. See tests/attacks/README.md for the one
thing they do NOT do: reproduce the libwebp crash itself. They over-subscribe at
length 1, which libwebp 1.3.1 catches with its own first-level guard before the
vulnerable second-level table code runs. Reproducing the actual overflow needs a
code that passes that guard and overflows a second-level table -- the public
proof-of-concept, referenced by hash in the README, not committed here.

Our decoder's defence against this bug class does not depend on reproducing the
crash: it is structural and proved (Proofs/PrefixCodes.lean), not a test that one
crafted file is refused.
"""
import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "tests" / "attacks"


class BitWriter:
    """LSB-first within each byte, matching the decoder's BitReader."""
    def __init__(self):
        self.bytes = bytearray()
        self.cur = 0
        self.nbits = 0

    def bits(self, value, count):
        for i in range(count):
            self.bit((value >> i) & 1)
        return self

    def bit(self, b):
        if b:
            self.cur |= (1 << self.nbits)
        self.nbits += 1
        if self.nbits == 8:
            self.bytes.append(self.cur)
            self.cur = 0
            self.nbits = 0
        return self

    def finish(self):
        if self.nbits:
            self.bytes.append(self.cur)
            self.cur = 0
            self.nbits = 0
        return bytes(self.bytes)


def container(payload):
    """Wrap a VP8L bitstream body in a RIFF/WEBP/VP8L container.

    The 5-byte VP8L header declares a 1x1 image (both fields zero = value-1).
    """
    header = bytes([0x2F]) + struct.pack("<I", 0)   # signature + 14b w-1, 14b h-1, ...
    vp8l = header + payload
    if len(vp8l) % 2 == 1:
        vp8l += b"\x00"
    chunk = b"VP8L" + struct.pack("<I", len(header) + len(payload)) + vp8l
    return b"RIFF" + struct.pack("<I", 4 + len(chunk)) + b"WEBP" + chunk


def oversubscribed_code_length_code():
    """A code-length code with three one-bit symbols.

    Three codes of length 1 claim 3 * 2^14 of a 2^15 space: over-subscribed, the
    CVE-2023-4863 bug class, caught the moment the decoder builds the code that
    describes the main code's lengths. (libwebp 1.3.1 also refuses this, via its
    first-level guard; it is not the second-level overflow the CVE exploited.)
    """
    w = BitWriter()
    w.bits(0, 1)           # transforms: none
    w.bits(0, 1)           # colour cache: none
    w.bits(0, 1)           # meta prefix codes: none
    # First prefix code (green), normal form.
    w.bits(0, 1)           # not simple
    w.bits(0, 4)           # num_code_lengths = 4
    # Four 3-bit lengths, in the prescribed order: slots 17, 18, 0, 1.
    # Give three of them length 1 -> over-subscribed code-length code.
    w.bits(1, 3)           # slot 17 -> length 1
    w.bits(1, 3)           # slot 18 -> length 1
    w.bits(1, 3)           # slot 0  -> length 1
    w.bits(0, 3)           # slot 1  -> length 0
    return container(w.finish()), "invalidHuffman"


def oversubscribed_main_code():
    """A valid code-length code, then main-code lengths that over-subscribe.

    The code-length code assigns length 1 to symbols 1 and 2 (a complete 2-symbol
    code: symbol 1 -> '0', symbol 2 -> '1'). Then the main code's lengths are all
    given as 1 via repeats, so hundreds of symbols claim length 1 -> massively
    over-subscribed, caught by the main code's Kraft walk rather than the
    code-length code's.
    """
    w = BitWriter()
    w.bits(0, 1); w.bits(0, 1); w.bits(0, 1)
    w.bits(0, 1)           # not simple
    w.bits(0, 4)           # num_code_lengths = 4: slots 17, 18, 0, 1
    w.bits(0, 3)           # slot 17 -> 0
    w.bits(0, 3)           # slot 18 -> 0
    w.bits(1, 3)           # slot 0  -> length 1
    w.bits(1, 3)           # slot 1  -> length 1
    # code-length code now: symbol 0 -> '0', symbol 1 -> '1'
    w.bits(0, 1)           # max_symbol not given: read the whole alphabet
    # Emit length-1 codes (symbol 1 -> bit '1') for many symbols. Even a handful
    # over-subscribes, and the decoder reads the full 280-symbol green alphabet.
    for _ in range(280):
        w.bits(1, 1)       # code-length symbol 1 -> literal length 1
    return container(w.finish()), "invalidHuffman"


def incomplete_code():
    """A code-length code naming one symbol at length 2: incomplete, not full."""
    w = BitWriter()
    w.bits(0, 1); w.bits(0, 1); w.bits(0, 1)
    w.bits(0, 1)
    w.bits(0, 4)           # 4 code lengths
    w.bits(0, 3); w.bits(0, 3)     # slots 17, 18 -> 0
    w.bits(2, 3)           # slot 0 -> length 2  (single symbol at length 2)
    w.bits(0, 3)           # slot 1 -> 0
    return container(w.finish()), "invalidHuffman"


def oversized_declaration():
    """A header claiming 16384x16384 = 268 MP, above the 64 MP default."""
    header = bytes([0x2F]) + struct.pack("<I", (16383) | (16383 << 14))
    chunk = b"VP8L" + struct.pack("<I", len(header)) + header + b"\x00"
    return b"RIFF" + struct.pack("<I", 4 + len(chunk)) + b"WEBP" + chunk, "tooLarge"


def truncated_in_header():
    """A VP8L chunk that ends in the middle of the 5-byte header."""
    header = bytes([0x2F, 0x00])
    chunk = b"VP8L" + struct.pack("<I", len(header)) + header
    return b"RIFF" + struct.pack("<I", 4 + len(chunk)) + b"WEBP" + chunk, "truncated"


def truncated_mid_stream():
    """A well-formed start that stops before the pixels are read."""
    body, _ = oversubscribed_main_code()
    return body[: len(body) - 20], "truncated"


def bad_vp8l_signature():
    """A VP8L chunk whose signature byte is not 0x2F."""
    header = bytes([0x55]) + struct.pack("<I", 0)
    payload = header
    chunk = b"VP8L" + struct.pack("<I", len(payload)) + payload + b"\x00"
    return b"RIFF" + struct.pack("<I", 4 + len(chunk)) + b"WEBP" + chunk, "badVp8lSignature"


def bad_version():
    """A VP8L header with version 1, which is not defined."""
    # version is the top 3 bits of the 32-bit header field.
    header = bytes([0x2F]) + struct.pack("<I", (1 << 29))
    chunk = b"VP8L" + struct.pack("<I", len(header)) + header + b"\x00"
    return b"RIFF" + struct.pack("<I", 4 + len(chunk)) + b"WEBP" + chunk, "unsupportedVersion"


def repeated_transform():
    """The subtract-green transform declared twice."""
    w = BitWriter()
    w.bits(1, 1); w.bits(2, 2)     # transform present, kind 2 (subtract-green)
    w.bits(1, 1); w.bits(2, 2)     # present again, same kind -> refused
    w.bits(0, 1)
    return container(w.finish()), "invalidReference"


def not_a_webp():
    """Random-looking bytes with no RIFF/WEBP header."""
    return bytes(range(64)), "notWebP"


def vp8x_container():
    """An extended (VP8X) container, refused rather than routed onward."""
    vp8x = b"VP8X" + struct.pack("<I", 10) + bytes(10)
    return b"RIFF" + struct.pack("<I", 4 + len(vp8x)) + b"WEBP" + vp8x, "unverifiableContainer"


ATTACKS = {
    "oversubscribed-code-length-code.webp": oversubscribed_code_length_code,
    "oversubscribed-main-code.webp": oversubscribed_main_code,
    "empty-main-code.webp": incomplete_code,
    "oversized-declaration.webp": oversized_declaration,
    "truncated-in-header.webp": truncated_in_header,
    "truncated-mid-stream.webp": truncated_mid_stream,
    "bad-vp8l-signature.webp": bad_vp8l_signature,
    "bad-version.webp": bad_version,
    "repeated-transform.webp": repeated_transform,
    "not-a-webp.webp": not_a_webp,
    "vp8x-container.webp": vp8x_container,
}


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    manifest = OUT / "expected.txt"
    lines = []
    for name, fn in ATTACKS.items():
        data, expected_tag = fn()
        (OUT / name).write_bytes(data)
        lines.append(f"{name}\t{expected_tag}")
        print(f"  wrote {name:44s} expect {expected_tag}  ({len(data)} bytes)")
    manifest.write_text("\n".join(lines) + "\n")
    print(f"\n{len(ATTACKS)} attack files, manifest at {manifest.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
