# Contributing to lean-webp

Thanks for your interest in contributing. lean-webp is a WebP lossless decoder
written in Lean 4, with its bounds, termination and malformed-input handling
machine-checked for every possible input. It ships as a library (`LeanWebP`) and a
decoder CLI (`webp-verify`). This guide covers how to build it, the standards we hold
code to, and how to send a change. It follows the shared contribution standard used
across the [Beneficial AI Foundation](https://github.com/Beneficial-AI-Foundation)
Lean projects.

## Prerequisites

Install [`elan`](https://github.com/leanprover/elan), the Lean toolchain manager.
It reads `lean-toolchain` and fetches the exact Lean/Lake version this project
uses, so you don't install Lean by hand:

```sh
curl https://elan.lean-lang.org/elan-init.sh -sSf | sh
```

You also need a C compiler (the decoder compiles to native code through C) and
**Python 3** (for the axiom audit and conformance scripts). There are no external
Lake dependencies — core Lean + Std only, so `lake build` works offline. lean-webp
builds on **macOS and Linux** (no Windows).

## Building

```sh
lake build                     # builds the library and the webp-verify CLI,
                               # and checks every proof
./.lake/build/bin/webp-verify decode FILE.webp -o out.pam
```

## Testing

```sh
./scripts/check.sh             # proofs, gates, axiom audit, and the unit-test suites
```

`scripts/check.sh` rebuilds (so Lean re-checks everything), runs the axiom audit
(`scripts/audit.py`) and then every unit-test suite. The conformance check against
libwebp (byte-for-byte on images libwebp itself encoded) is run separately:

```sh
./scripts/fetch-reference-tools.sh                         # build libwebp once
python3 -I scripts/check-conformance.py --count 1000 --size 96
```

Continuous integration runs the build and `scripts/check.sh` on Linux and macOS, and
the conformance check on Linux, for every push and pull request (see
`.github/workflows/`). Please make sure these pass locally before opening a PR.

## Proof discipline

Correctness here comes from machine-checked proofs, so the sources must stay free of
proof escape hatches. `scripts/audit.py` (run by `scripts/check.sh`) enforces this
and the build fails on a hit:

- **No `sorry`, `admit`, `native_decide`, `partial`, `unsafe`, `implemented_by`,
  `@[extern]` or unchecked indexing (`get!`, `xs[i]!`, …)** in release code.
- The axiom audit pins the central theorems to `propext`, `Classical.choice` and
  `Quot.sound`; a spec that comes to depend on anything else fails the audit.
- The two central theorems are `canonical_lookup_in_range` and
  `kraft_condition_of_walk` in `LeanWebP/Proofs/PrefixCodes.lean`.

## Submitting a change

1. **Branch** off `main` (or fork the repository).
2. Keep each pull request focused, and add or update a proof/spec or test for
   behaviour you change.
3. Make sure `lake build` and `./scripts/check.sh` pass, and that CI is green.
4. Write a clear PR description: what changed, why, and how you verified it.
5. By contributing, you agree your contribution is licensed under this repository's
   license, and you certify the
   [Developer Certificate of Origin](https://developercertificate.org/) — add a
   `Signed-off-by: Your Name <you@example.com>` line to your commits (`git commit -s`).

## Reporting issues

Open a GitHub issue with a clear title, what you expected, what happened, and the
smallest WebP file that reproduces it. Security-sensitive reports can be sent
privately to **support@beneficialaifoundation.org** instead of a public issue.

## Code of conduct

Be respectful and constructive. Harassment or abuse is not tolerated. Maintainers may
remove comments, commits or contributions that don't meet this standard.
