# W26 wide-symbol inlining trial

The W24 clean photo profile attributed 92/990 samples to `WideSymbol.block`, which expands eight early Huffman depths before the shared 9–15-bit scan. The trial added `@[inline]` to the block, preserving `block_eq` and `resolve_eq`; a clean Lean/static build completed.

Against the W24 control runner, 12 paired rounds measured mixed 0.99195× (one-sided upper 0.99292×), and photo 0.99156×. Six independent process sets measured mixed 1.00008× (upper 1.00726×) and photo 0.98615× (0.98440–0.98778). The same fresh sets measured icon 1.00820× (1.00211–1.01443), narrow 1.01396× (1.00461–1.02391), and sprite 1.01251× (1.00492–1.02053).

Discard this candidate: the fresh mixed interval is inconclusive, and three workload classes show repeatable slowdowns. The source is restored to W24. Raw observations, run metadata, scripts, and runner hash are in [`measurements.tar.gz`](measurements.tar.gz).

## Next dispatch

W27 targets `WordCopy.loop`, which accounts for 305/974 sampled frames on texture and 135/1,000 on sprite. Test a two-pixel unroll for distance-greater-than-one copies. The proof must preserve forward overlapping-copy semantics for every distance and tail length, using `WordCopy.copy_eq` as the public refinement boundary. Compare texture, sprite, and the class-balanced mixed suite with W24.
