# lean-webp

A WebP **lossless** (VP8L) image decoder written in Lean 4, with machine-checked
proofs about its memory behaviour, termination and output shape.

Image decoders are the classic zero-click attack surface: messaging apps and
image pipelines decode untrusted attachments automatically, and the decoders are
old, complex C. [CVE-2023-4863](https://nvd.nist.gov/vuln/detail/CVE-2023-4863)
was a heap out-of-bounds write in libwebp's lossless prefix-code table builder,
exploited in the wild. This decoder is built so that bug class cannot be written.

> **Status: skeleton.** The specification, error model, size gate and CI gates
> build and pass. The bitstream decoder is not implemented yet, so
> `webp-verify decode` currently refuses everything. See [LIMITS.md](LIMITS.md).

## Build

Requires [elan](https://github.com/leanprover/elan). No other dependencies: the
project uses core Lean and `Std` only, so the build works offline.

```bash
lake build
./.lake/build/bin/webp-verify version
```

## Use

```
webp-verify decode <in.webp> [-o <out.png>]   decode, or explain the refusal
webp-verify info   <in.webp>                  report format and dimensions
```

Exit codes: `0` decoded, `1` usage or I/O error, `2` refused as invalid or
malicious, `3` refused as valid but out of scope (lossy, animation).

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
| `ffi/` | Thin C API, unproved and trusted. |
| `Cli/` | `webp-verify`. |
| `tests/`, `bench/` | Conformance, differential, fuzzing, attack corpus, benchmarks. |
| `playground/` | Static page plus a thin HTTP wrapper around `webp-verify`. |
| `docs/` | `PROOFS.md`, `DESIGN.md`, demo script. |

## Reference

WebP is specified in [RFC 9649](https://www.rfc-editor.org/rfc/rfc9649.html)
(Zern, Massimino, Alakuijala; November 2024); the lossless bitstream is Section 3.
libwebp is the behavioural reference for conformance testing.
