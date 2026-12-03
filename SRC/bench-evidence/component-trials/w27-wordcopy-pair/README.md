# W27 two-write word-copy trial

W24 profiling assigned 305/974 texture samples and 135/1,000 sprite samples to `WordCopy.copy`. The candidate unrolled two forward writes in the USize loop. The second write reads from the vector after the first, preserving overlapping-copy semantics. A strong-induction refinement proved the new loop equal to the original loop for every input length; the full static build completed with `WordCopy.copy_eq` intact.

Against the W24 runner, 12 paired rounds measured mixed 1.00452× (upper 1.00634×), texture 0.98653×, palette 1.03361×, and large 1.01672×. Twelve fresh-process sets measured mixed 0.99943× (0.99515–1.00366), texture 0.99517× (0.96558–1.02204), icon 1.00534× (1.00124–1.00960), and narrow 1.00666× (1.00038–1.01290).

Discard the candidate: the mixed and target texture improvements are inconclusive, while icon and narrow slowdowns repeat across fresh sets. The W24 source remains accepted. Raw timings, scripts, metadata, aggregation, runner hash and the exact patch are preserved here.

## Next dispatch

W28 targets `extendTiles` on sprite (148/1,000 sampled frames). The hypothesis is that carrying the next tile boundary forward by addition will reduce repeated shift/multiply work while scanning adjacent equal modes. Prove the same covered interval and endpoint as `extendTiles_bounds`, then compare sprite and the class-balanced mixed suite against W24.
