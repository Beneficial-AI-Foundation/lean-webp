# VP8L optimization progress

**Current decision: DRAFT.** The accepted decoder is the original `8c58edf5ee716d93cd3b06d6256b97807c8514ae`. No optimized implementation has been promoted. The qualifying PR-head/libwebp ratio is **unmeasured**. The [plan](plan.md) defines the all-input equivalence theorem and the performance threshold for requesting review.

| Dispatch field | Current value |
|---|---|
| Integration branch and base | `perf/verified-vp8l-optimization` → `main` |
| Next assignment | **W0**, freeze `decodeRef` and establish the three-way benchmark on a named host |
| W0 deliverables | Reference dependency boundary, public entry-point wiring, benchmark command, manifest and holdout hashes, raw paired timings, profile, and initial memory baseline |
| Performance comparator | libwebp `v1.6.0`, upstream commit `4fa21912338357f89e4fd51cf2368325b59e9bd9`. Existing conformance comparator is `1.3.2`. |
| Next decision | Select W1 only after W0 identifies which stage consumes the most recoverable time. Preserve the W0 baseline data for comparison throughout the PR. |

## Recorded runs

| ID and date | Input and experiment | Result | Decision |
|---|---|---|---|
| P0 · 2026-11-24 | Original commit above, Linux aarch64, Lean 4.36.0. `./scripts/check.sh`, then `webp-verify decode tests/samples/lossless-64x48.webp -o <temporary.pam>` and byte comparison to the committed expected PAM. | Build passed, 40 baseline declarations audited, all 85 unit checks passed. The 64×48 output matched byte for byte. | Source and golden baseline ready. Timing and full differential qualification remain open. |
| P1 · 2026-11-24 | Installed `lean-lsp-mcp==0.33.0` using uv and registered the `lean-lsp` stdio server in local Codex. Queried `LeanWebP/Proofs/SizeLimits.lean` over MCP. | `lean_diagnostic_messages` returned success and zero items. `lean_goal` at line 32 showed the obligation `decode cfg b = Except.error (DecodeError.tooLarge hdr.pixelCount)` under the inspect and oversize hypotheses. Starting the server with the checked-in MCP config also returned the public signature of `LeanWebP.decode` via `lean_hover_info`. | Proof tooling is working against this checkout. Use the worktree's absolute file path in each worker session. |
| P2 · 2026-11-24 | Pre-optimization conformance at `e3e5292`, with decoder sources identical to `8c58edf`. Ran `lake build`, `./scripts/fetch-reference-tools.sh` and `python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1`. | `1000/1000 matched libwebp exactly` with dwebp 1.3.2. The comparison checked dimensions and every PAM pixel byte. | Baseline passes the seeded RGB comparison. Repeat at the qualification head. |
| P3 · 2026-11-24 | Sampling preflight at `e3e5292`. Encoded a 768×768 P6 raster from Python `random.Random(1).randbytes(768*768*3)` with cwebp 1.3.2 `-lossless -z 1`. Encoded SHA-256 `f99bfa8fa7ac1ca6aee1438615e06847e2b5966588e8236b99d81cfbb5613cdf`. Ran `perf record -e cpu-clock:u -F 999 -g -- .lake/build/bin/webp-verify decode <noise.webp>` without PAM output. | Of 174 samples, 37.93% landed in `PrefixCode.step` and 28.16% in `BitReader.readBit` (self time). The generated C for a successful bit read allocates a pair and an `Except.ok` wrapper. | Collect profiles on the mixed in-memory workload before choosing W1. On this host `perf` requires `LD_PRELOAD=/lib/aarch64-linux-gnu/libtinfo.so.6` to resolve libslang's `tgetflag`. |

The historical figures are 355 ms versus 13 ms on 512×512 noise, and 29 ms versus 3.5 ms on a 180×180 gradient. These are two measurements from the repository and are excluded from the new benchmark series. The host's pkg-config reports libwebp 1.5.0, so the W0 speed runner must verify which library it actually loads. [Historical measurements](LIMITS.md)

## Gotchas for the next dispatch

| Observation | Consequence for implementation or measurement |
|---|---|
| `check-conformance.py` currently exits zero when a tool is missing. It also counts an unsupported result separately and can exit zero with fewer matches than requested. | Preflight every executable, assert the expected number of inputs and matches, and publish the complete counts. A green exit alone is insufficient. [Harness](scripts/check-conformance.py) |
| The existing conformance generator feeds RGB PPMs and starts a fresh process per image. The CLI's PAM writer extracts four bytes per pixel. | Add alpha/transparent and real inputs, keep independent conformance, and time in-process decode on pre-encoded bytes. Channel conversion or process startup can dominate small images. [Harness](scripts/check-conformance.py) · [CLI](Cli/Main.lean) |
| `Header.checkSize` is required before the allocating body. The original bit reader stops at the chunk's declared end even if more bytes exist in the outer file. | Keep the pre-allocation proof on the fast path and prove word lookahead cannot extend the logical window. End results alone do not establish evaluation order or peak memory. [Entry point](LeanWebP/Decoder/Decode.lean) · [Bit reader](LeanWebP/Decoder/BitReader.lean) |
| A singleton Huffman code consumes zero bits. Stable order within a length class affects the symbol. Full-width lookahead can fail at the tail while the original decoder still has enough bits for a short code. | Include the logical reader position in the simulation lemma. Test singleton and short-tail paths and fall back to the canonical path when necessary. [Prefix decoder](LeanWebP/Decoder/PrefixCode.lean) |
| LZ77 copies may overlap. The current loop updates the pixel vector first and inserts the copied pixels into the color cache in forward order. | Compare intermediate pixel prefixes and cache slots for a fused loop. Bulk copies from a snapshot and reordered cache updates can change later pixels. [LZ77](LeanWebP/Decoder/Lz77.lean) · [Pixel loop](LeanWebP/Decoder/Pixels.lean) |
| `readGroups` processes codes through the highest group ID signaled by the entropy image. Large lookup tables multiplied by many groups can cost more than the pixels. | Profile setup and peak memory on multi-group inputs. Bound optional acceleration storage and retain a canonical decoding fallback with identical behavior. [Top-level image decoder](LeanWebP/Decoder/Decode.lean) |
| The current axiom script enumerates declarations by name. Its shell gate looks for particular failure strings, and the source scans target specific directories. | Add new proof names and scan locations when the fast path lands. Verify the allowlist and expected declaration coverage explicitly. Keep performance-only glue out of the decoder's dependency graph. [Audit list](scripts/axioms.lean) · [Guard](scripts/check.sh) |
| The current lossless reference intentionally refuses extended containers. A refusal can be routable or fail closed, and its payload is observable in the CLI. | Compare full `Except DecodeError Image` results with frozen Lean on every input. libwebp supplies the pixel oracle only on the agreed success corpus. [Limits](LIMITS.md) · [Error contract](LeanWebP/Error.lean) |

## Per-experiment entry

Append a row to **Recorded runs** and the following details for each measured candidate, including rejected ones. Keep raw results at a durable, commit-addressed location and link them here. Update **Current decision** and **Next assignment** at integration.

| Field | Record |
|---|---|
| Identity | Wave, date, owner, base/head commits, benchmark/manifest revision, machine and toolchain |
| Hypothesis | Profiled stage and share of baseline time, predicted effect, component and proof relation |
| Evidence | Exact commands and seeds, result counts, local and public theorem names, axiom audit, profile and raw timing links |
| Performance | Original/last accepted/head/libwebp times, head-to-libwebp ratio and interval, class medians/p95, peak RSS, outliers and any changed allocations |
| Decision | Accept, discard or repeat with reason. Note compatibility or measurement gotchas, next owner/task, and how to resume from the last accepted commit. |
