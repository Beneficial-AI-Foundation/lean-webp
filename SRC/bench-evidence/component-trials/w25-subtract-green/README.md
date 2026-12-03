# W25 subtract-green trials

W25 targeted the `Array.map` subtract-green cost in the W24 large-image profile. All arms were compared with the W24 integrated head `13a3c74d2557a3f92d2cd8dd6d8ae4ae22b1b519`, on the pinned development manifest (`ac45cebc54901540c3eb82754abdbfafa2ad82d2b40c9a2198b56c8f79e439253`) and CPU 6 of the recorded AArch64 host. Runner and toolchain details are in each archived `timing.json`; the control runner SHA-256 is `3acd03e7024c943c9f568b0656b48c6bb3620e9553d9654230400fb4ddfeaf30`.

The W24 large profile assigned 201/1,011 samples to `Transforms.apply`'s vector map. A machine-indexed sweep gave a large-image gain, but each thresholded variant introduced a repeatable icon slowdown in independent process sets. The image-level dispatch moved the guard outside per-transform dispatch but still regressed icon, noise and photo. No candidate was integrated.

| Arm | Change and evidence | Decision |
|---|---|---|
| Inline callback | Replace vector map callback with an inline specialized pixel operation. Twelve paired rounds: mixed 1.0035×, upper 1.0052×; large 1.0506×. | Discard: slower mixed and large. The exact patch, validation and raw results are in this directory. |
| Word loop | Proved USize traversal using the existing word sweep. Twelve paired rounds: mixed 1.0037×, upper 1.0054×; large 0.9674×, sprite 1.0475×, texture 1.0469×. | Discard: reproducible mixed regression, with material sprite and texture regressions. |
| 512K guard | Use the proved word loop only for vectors of at least 524,288 pixels. Twelve paired rounds: mixed 0.9880× (upper 0.9907×); twelve fresh launch sets: 0.9937× (0.9896–0.9977). Fresh icon was 1.0058× (1.0018–1.0096), large 0.9301× (0.9198–0.9401). | Discard: repeatable icon regression despite a mixed gain. |
| 1M guard | Raise the threshold to 1,048,576 pixels. Twelve paired rounds: mixed 0.9897× (upper 0.9918×); twelve fresh sets: 0.9883× (0.9855–0.9909). Fresh icon was 1.0037× (1.0008–1.0065), large 0.9300× (0.9188–0.9402). | Discard: repeatable icon regression. |
| Image-level dispatch | Move the threshold to `applyAll` and keep the small-image transform loop on the W24 path. The refinement theorem compiled. Twelve paired rounds: mixed 0.9883× (upper 0.9909×); six fresh sets: 0.9954× (upper 1.0010×). Fresh icon was 1.0063× (1.0013–1.0116), noise 1.0086× (1.0044–1.0130), and photo 1.0034× (1.0003–1.0066). | Discard: inconclusive mixed result and repeatable class regressions. |

Raw paired and fresh observations, scores, scripts, run metadata, and runner hashes are preserved in the adjacent `.tar.gz` files. `image-dispatch.patch` records the final proved prototype against W24. The 1M candidate's exact fresh-session aggregation is in `megapixel-fresh-combined.json`; the 512K aggregation is in `threshold-fresh-combined.json`.

## Decision and next dispatch

Restore the W24 implementation; no W25 source change qualifies under the plan's requirement to discard reproducible regressions. The next profile target is `Fast.PreparedKernel.go` on `dev-photo.webp` (338/990 sampled frames in the W24 clean profile). W26 will test whether specializing the callback-heavy `withSpan` and `withToken` helpers reduces prepared-kernel time without slowing the mixed suite. Its proof obligation remains `PreparedKernel.run_eq`; compare against W24 and retain the frozen `MultiLookup.loop` reference.
