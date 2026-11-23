# lean-webp

A WebP **lossless** (VP8L) image decoder written in Lean 4, with machine-checked
proofs about its memory behaviour, termination and output shape.

Image decoders are the classic zero-click attack surface: messaging apps and
image pipelines decode untrusted attachments automatically, and the decoders are
old, complex C. [CVE-2023-4863](https://nvd.nist.gov/vuln/detail/CVE-2023-4863)
was a heap out-of-bounds write in libwebp's lossless prefix-code table builder,
exploited in the wild. This decoder is built so that bug class cannot be written.

> **Status: the decoder is feature-complete for WebP lossless.** All four inverse
> transforms, the colour cache, backward references and meta prefix codes are
> implemented, and **1,000 of 1,000** generated images decode pixel-identically to
> libwebp. No image has ever decoded to wrong pixels. Of 45 theorems, **44 are
> proved**; the one open statement is property 5, that decoding inverts encoding,
> which is stated and tested but not proved. Two caveats belong with those
> figures, both in [docs/PROOFS.md](docs/PROOFS.md): the specification's Kraft
> condition was restated by length class in order to close another proof, and the
> count went *up* by one `sorry` when the encoder was written, because the
> property previously had no statement at all. Extended `VP8X` containers are
> refused — see [LIMITS.md](LIMITS.md).

## Build

Requires [elan](https://github.com/leanprover/elan). No other dependencies: the
project uses core Lean and `Std` only, so the build works offline.

```bash
lake build
./.lake/build/bin/webp-verify version
```

## Use

The library is a **router, not a replacement**: it decodes lossless WebP and
tells you when a file is something else, so you keep your existing decoder for
lossy VP8 and other formats. Intended for pipelines that decode untrusted
uploads, where each image is decoded once on ingest and the latency budget is
generous.

```c
#include "lean_webp.h"

LeanWebPInit();
int w, h; uint8_t* rgba;
switch (LeanWebPDecodeRGBA(data, size, &w, &h, &rgba)) {
  case LEAN_WEBP_OK:           use(rgba, w, h); LeanWebPFree(rgba); break;
  case LEAN_WEBP_NOT_LOSSLESS: fall_back_to_libwebp(data, size);    break;
  case LEAN_WEBP_REJECTED:     reject_upload();                     break;
}
```

**The three-way split is the whole point.** `if (status != LEAN_WEBP_OK) { use
libwebp; }` makes your program strictly less safe than plain libwebp, because a
crafted lossless file this library refuses is exactly the file you do not want
reaching libwebp. Guard fall-backs with `LeanWebPMayFallBack(status)`.
[ffi/lean_webp.h](ffi/lean_webp.h) spells this out.

```bash
./scripts/build-c-api.sh      # static library plus its test program
```

The CLI is for demonstrations and for the test harnesses, not for production
pipelines:

```
webp-verify decode <in.webp> [-o <out.pam>]   decode, or explain the refusal
webp-verify info   <in.webp>                  report format and dimensions
webp-verify encode <in.pam>  -o <out.webp>    encode (minimal subset)
```

Exit codes: `0` decoded, `1` usage or I/O error, `2` refused — do not pass the
bytes to another decoder, `3` not a lossless WebP — another decoder may have it.

## What is actually proved

Five properties, stated precisely in [docs/PROOFS.md](docs/PROOFS.md) with the
`#print axioms` output for each. The short version, and the parts that are only
*tested* rather than proved, are in [LIMITS.md](LIMITS.md). Read that file before
repeating any claim from this one.

The honest summary: this removes one well-known bug class from one widely
attacked decoder. It does not stop spyware.

## Repository layout

| Path | What it is |
|---|---|
| `LeanWebP/Spec/` | What "correct" means. Small, meant to be read by humans. |
| `LeanWebP/Decoder/` | The code that runs. Reviewed via the proofs. |
| `LeanWebP/Proofs/` | One file per property. |
| `ffi/` | The C API. Thin, unproved, trusted glue over the verified core. |
| `Cli/` | `webp-verify`. |
| `tests/`, `bench/` | Conformance, differential, fuzzing, attack corpus, benchmarks. |
| `playground/` | Static page plus a thin HTTP wrapper around `webp-verify`. |
| `docs/` | `PROOFS.md`, `DESIGN.md`, demo script. |

## Playground

A server-backed page where you can drop a WebP file and watch the real verified
decoder's verdict — the decoded image, or the refusal and its reason.

```bash
python3 playground/server.py      # open http://localhost:8017/
```

The decoder runs server-side: the page calls the same `webp-verify` binary you can
run locally, not a browser reimplementation and not a simulation. See
[playground/](playground/) and the 2-minute [demo script](docs/demo-script.md).

## Reference

WebP is specified in [RFC 9649](https://www.rfc-editor.org/rfc/rfc9649.html)
(Zern, Massimino, Alakuijala; November 2024); the lossless bitstream is Section 3.
libwebp is the behavioural reference for conformance testing.
