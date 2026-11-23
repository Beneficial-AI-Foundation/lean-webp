# Hands-on walkthrough

How to build `lean-webp`, run it, and check every claim it makes — by hand, as a
person at a terminal. Nothing here needs root. One step (the reference tools)
needs network access once; everything else works offline.

If you only do two things: run **Step 1** (build) and **Step 3** (check the
proofs). Those are the heart of the project and need no network.

---

## 0. What you need

| Tool | Why | Install |
|---|---|---|
| [`elan`](https://github.com/leanprover/elan) | the Lean toolchain manager; it fetches the pinned Lean 4.36.0 automatically | `curl https://elan.lean-lang.org/elan-init.sh -sSf \| sh` |
| a C compiler | the C API and CLI link through it (`gcc` or `clang`) | usually already present |
| `python3` with Pillow | the test harnesses and the playground | `python3 -m pip install --user pillow` |

You do **not** need `cmake`, `ninja`, `libwebp`, or sudo. The project depends only
on core Lean and `Std`, both shipped with the toolchain, so the build is offline.

Check you have the basics:

```bash
elan --version && cc --version | head -1 && python3 -c "import PIL; print('Pillow', PIL.__version__)"
```

---

## 1. Build it (offline, ~2 minutes the first time)

```bash
cd lean-webp
lake build
```

`elan` reads `lean-toolchain`, installs Lean 4.36.0 if needed, and Lake compiles
the library, the `webp-verify` CLI, and the test runner. Success ends with:

```
Build completed successfully (NN jobs).
```

If the build does **not** end that way, stop — nothing below will be meaningful.
A `declaration uses 'sorry'` warning is expected for exactly one theorem
(property 5, the encoder round-trip; see Step 3).

---

## 2. Run it

The CLI is `./.lake/build/bin/webp-verify`.

```bash
./.lake/build/bin/webp-verify version
```

**Decode a real file.** The repository ships a valid lossless sample:

```bash
./.lake/build/bin/webp-verify info   tests/ffi/samples/lossless-64x48.webp
./.lake/build/bin/webp-verify decode tests/ffi/samples/lossless-64x48.webp -o /tmp/out.pam
```

`info` prints `format: VP8L lossless  size: 64x48 ...`; `decode` writes a PAM
image and prints `OK  decoded 64x48 ...`.

**See a refusal.** The repository ships malformed files that must be rejected:

```bash
./.lake/build/bin/webp-verify decode tests/attacks/oversubscribed-main-code.webp
```

```
REJECT  invalidHuffman: invalid prefix code: over-subscribed at length 1: ...
        no memory was written outside the decoder's buffers
```

Exit codes: `0` decoded, `1` usage/IO, `2` refused (invalid or malicious), `3`
refused (valid but out of scope, e.g. lossy). Check one:

```bash
./.lake/build/bin/webp-verify decode tests/attacks/oversubscribed-main-code.webp; echo "exit $?"
```

---

## 3. Check the proofs (offline — this is the point of the project)

The proofs are checked by `lake build` itself: Lean's kernel rejects any file
that does not typecheck. Two scripts make the result legible.

**What rests on what.** Every theorem the project claims, and whether its proof
depends on anything beyond Lean's own logic:

```bash
./scripts/check-axioms.sh
```

Expect `45 theorems audited, 7 of them axiom-free` and `axiom audit passed`. It
fails if any *proved* theorem secretly depends on `sorryAx` (an unproved
statement) or `native_decide` (which would move trust to the compiler). Exactly
one statement is listed as open — property 5 — and it is named explicitly.

**No forbidden constructs.** The decoder core must contain no `panic!`, no
`partial def`, no crashing array accessors:

```bash
./scripts/check-gates.sh
```

Expect `all gates passed` and a count of incomplete declarations (`1`, the open
property 5).

**Read what is proved, in English.** `docs/PROOFS.md` states each property, the
theorem that establishes it, and — importantly — where the specification was
restated to make a proof tractable, and what the one open `sorry` is. Read it; it
is written to be read.

---

## 4. Run the test suite

### Tier A — offline (no network)

```bash
./.lake/build/bin/webp-test          # 92 hand-computed unit checks
./scripts/build-c-api.sh             # build the C router API + its test
./.lake/build/capi/ctest tests/ffi/samples/*.webp
./scripts/check-attacks.py           # every attack file refused, for the right reason
```

`webp-test` checks the bit reader, prefix codes, LZ77, colour cache, transforms,
the encoder round-trip, and decodes the sample and attack files — each against a
value worked out by hand, not against the code's own output.

`ctest` exercises the C API and the **fail-closed routing rule**: the one contract
that matters if you embed this beside libwebp.

### Tier B — needs network once (builds the libwebp reference tools)

```bash
./scripts/fetch-reference-tools.sh   # downloads + builds libwebp 1.3.2 and 1.3.1, offline after this
```

This verifies tarball checksums, then builds `cwebp`/`dwebp` (the reference) and a
1.3.1 `dwebp` with AddressSanitizer (for the demo). Once built, these run offline.
Now the differential checks:

```bash
./scripts/check-constants.py                       # our format tables == libwebp's source
./scripts/check-conformance.py --count 200 --size 96   # our pixels == libwebp's, exactly
./scripts/check-encoder.py --count 60 --size 48    # libwebp reads back what our encoder writes
```

`check-conformance.py` is the claim most people care about: it generates images,
encodes them with `cwebp -lossless`, decodes with both, and compares every pixel.
Expect `200/200 matched libwebp exactly`.

### Tier C — the adversarial checks

```bash
./scripts/check-mutations.sh         # plant 7 deliberate bugs; confirm each is caught
```

This reports, for each planted defect, whether a **proof** caught it (the build
fails) or a **test** did. The split is the finding — see the table in
`docs/PROOFS.md`. Run it on a clean tree; it reverts each mutation itself.

---

## 5. The playground (browser)

```bash
python3 playground/server.py         # then open http://localhost:8017/
```

Drop a `.webp` file, or click a sample. A valid image decodes and displays with
timing; a malformed one shows the refusal and its reason. The decoder runs
**server-side** — the page calls the same binary you ran in Step 2, not a
reimplementation. The "Proved / Tested / Trusted" panel is the whole claim in
three boxes. Stop with Ctrl-C.

---

## 6. The fuzzer (optional, long-running)

```bash
./scripts/run-fuzz.sh 60 15          # a 60-second smoke run; must stay clean
```

It mutates the attack corpus and sample files and feeds the whole decoder,
catching crashes and hangs. Exit `0` is clean; a non-zero exit saves the offending
input under `tests/fuzz/findings/`. The full deliverable is a 24-hour run
(`./scripts/run-fuzz.sh 86400 15`). See `tests/fuzz/README.md` for what this does
and does not cover (it is coverage-blind, because the toolchain ships no
libFuzzer).

---

## 7. One command to check everything offline

```bash
lake build \
  && ./scripts/check-gates.sh \
  && ./scripts/check-axioms.sh \
  && ./.lake/build/bin/webp-test \
  && ./scripts/build-c-api.sh && ./.lake/build/capi/ctest tests/ffi/samples/*.webp \
  && ./scripts/check-attacks.py \
  && echo "ALL OFFLINE CHECKS PASSED"
```

Add Tier B and C after `./scripts/fetch-reference-tools.sh` if you have network.

---

## What each check corresponds to

| You ran | It establishes |
|---|---|
| `lake build` (no errors) | the proofs typecheck; the decoder is total and in-bounds |
| `check-axioms.sh` | the proofs rest on nothing but Lean's logic — no hidden `sorry`, no `native_decide` |
| `check-gates.sh` | no `panic!` / `partial def` / crashing accessors in the core |
| `webp-test` | each component is correct against hand-computed values |
| `ctest` | the C router API's fail-closed rule holds |
| `check-conformance.py` | **tested:** our pixels equal libwebp's, across many images |
| `check-attacks.py` | malformed files are refused, each for its intended reason |
| `check-mutations.sh` | the checks and proofs actually bite — and which is which |

Proved vs tested vs trusted is laid out in `LIMITS.md`. If a command here does not
behave as described, that is a documentation bug worth reporting — the guide is
meant to be followed literally.

---

## Troubleshooting

- **`lake: command not found`** — `elan` is not on your `PATH`. Open a new shell,
  or `source ~/.elan/env`.
- **The build downloads a Lean toolchain** — expected on first build; `elan` is
  fetching the pinned 4.36.0. Offline after that.
- **`check-conformance.py` says tools are missing** — run
  `./scripts/fetch-reference-tools.sh` first (Tier B); it needs network once.
- **`cc: command not found`** — install a C compiler, or point `CC` at one:
  `CC=clang ./scripts/build-c-api.sh`.
- **Pillow missing** — refusals and proofs still work; only decoded-image display
  and some harnesses need it. `python3 -m pip install --user pillow`.
