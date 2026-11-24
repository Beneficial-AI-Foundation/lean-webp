# W32 · paired prepared-token decoding

**Decision: reject; keep W24.** The prototype decoded a second prepared hit token inside the same selected span. A second-token miss returned through the existing cold path; the fast pair required the next position to remain in the span and the reservoir offset to be at most 24 bits.

The candidate's `go_eq` proof composes `withToken_spec`, `cold_eq`, and `writes_eq` for both writes. It carries the first write's updated pixel vector and color cache into the second lookup, and resumes with the second token's reader offset. Boundary and miss branches continue through the established implementation. `lake build LeanWebP.Decoder.Fast.PreparedKernel`, `lake build LeanWebP:static Bench:static`, and `./scripts/check.sh` passed. The check covered 108,552 vector comparisons, 8,960 prepared/frozen comparisons, and 18,480 cache folds. Logs and the exact candidate patch are included here.

The paired CPU 6 run used 12 rounds against W24 commit `6c0ef8eac2dbeddcb21d8d2cdab17628b8fea3f7`, with the frozen dev manifest (`ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219`). Candidate and control runner hashes are in `timing.json`. Paired mixed was **1.0089×** (one-sided 95% interval **1.0063–1.0114**). Photo improved to **0.9852×**, but tiled regressed to **1.0482×** across all 12 paired rounds; texture was **1.0640×**. The aggregate is a statistically supported slowdown.

Two additional counterbalanced fresh batches of six sessions were collected. Mixed ratios were **0.99764×** (95% interval 0.99090–1.00467) and **0.99777×** (0.99205–1.00373), both inconclusive. Photo improved in both (0.97065× and 0.97866×). Tiled was slower in both (1.00796× and 1.01043×); the second interval, 1.00173–1.01702, excludes parity. Palette was also slower in the second batch at 1.02156× (1.01114–1.03364). These results do not support accepting the photo-only win.

The attempted source was restored after archiving. W24 remains the accepted implementation. Raw paired and fresh observations, both scoring outputs, runner metadata, scripts, compile/check logs, and patch are preserved alongside this note.

- [Candidate patch](candidate.patch)
- [Paired score and raw observations](score.json) · [Runner metadata](timing.json) · [Paired rows](paired.jsonl)
- [Fresh batch one](fresh-score.json) · [observations](fresh.jsonl) · [metadata](fresh-meta.json) · [runner script](fresh.py)
- [Fresh batch two](fresh2-score.json) · [observations](fresh2.jsonl) · [metadata](fresh2-meta.json) · [runner script](fresh2.py)
- [Static build log](w32-static.log) · [Full check log](w32-check.log)

SHA-256 of the candidate patch: `5f531155d071976d056ca5728776bd13adc525b046c437eb53dd3b18c4c93f07`.
