# W36 · re-profile accepted W24 large and photo paths

**Outcome:** W35's regression tracks structural differences in the prepared path rather than absence of green misses: W24 has about 1,109 green misses on large and 1,947 on photo, but large has 261,335 prepared hits while photo has 30,261. The W35 inlined continuation therefore runs in a much hotter decoder loop on large. Its photo gain is plausible, but a new implementation should keep the recursive prepared loop compact and avoid extending its call stack.

## Reproduction and provenance

W24 source was restored at `505dd0190b58880ab8df3f57c3d5cd37f3d1b98e`. The profile runner SHA-256 is `3acd03e7024c943c9f568b0656b48c6bb3620e9553d9654230400fb4ddfeaf30`; the allocation runner SHA-256 is `dde28eab45498675a2110ec1b7106342c0824e192aa398161c5aa2f9ee5a4639`. Manifest SHA-256 is `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219`.

```sh
bench/build.sh
python3 -I bench/evidence/component-trials/w36-profile/profile.py
python3 -I bench/evidence/component-trials/w34-path-counts/instrument.py --out build/probes/w36-path-counts
python3 -I bench/evidence/component-trials/w36-profile/counts.py
```

The profile samples a warmed public decode at 997 Hz for about one second per image and records the separate allocation-only runner's requested bytes and calls. The path counter instrumenter modifies only a generated C copy, uses a separate diagnostic runner, and confirms the timed output sum matches the accepted W24 runner. It is not used for timing.

## Findings

| W24 input | Stage samples | Leading sampled leaves | Allocation calls / requested bytes per decode |
|---|---|---|---|
| Large, 1024×1024 | Inverse transforms 458/1,049 (43.7%); other 350; color cache 113; copy/cache 105 | `Transforms.apply` vector map 187; `PreparedKernel.go` 151; `Transforms.colorMode` 135 | 33,531 / 670,216 |
| Photo, 192×192 | Other 699/986; inverse transforms 213; prefix setup 40; cache 32 | `PreparedKernel.go` 301; `WideSymbol.block` 77; `WideSymbol.scan` 39; `SubimageWord.loop` 35 | 65,293 / 1,365,496 |

Diagnostic per-decode counts:

| Input | Prepared hits | Green misses | Red misses | Blue misses | Alpha misses | Span ends |
|---|---:|---:|---:|---:|---:|---:|
| Large | 261,335 | 1,109 | 1* | 0 | 0 | 9,118 |
| Photo | 30,261 | 1,947 | 588 | 542 | 0 | 8,490 |
| Tiled | 130,372 | 178 | 0 | 0 | 0 | 10,097 |

`*` The large red miss is the diagnostic worker's one warm-up decode divided by 181 total decodes; the measured repetitions have no red misses. The photo and tiled counts reproduce W34. The generated diagnostic output checksums equal the W24 runner's checksums on all three inputs.

W24's large profile is transform heavy, but previous W25 trials already tested the measured subtract-green map path and rejected the variants because of mixed or repeatable class regressions. The current data show `colorMode` is also substantial; W29's one-time predictor dispatch was tested and rejected. The more actionable new result is the W35 prepared-path interaction: photo has a high fallback-to-hit ratio, while large invokes the same enlarged `go` body roughly nine times more often per decode. This motivates testing a compact suffix probe that returns a hit-or-exact-miss result to the existing `go` loop, keeping recursive continuation and pixel/cache updates in `go` itself.

## Evidence

- [`profile.py`](profile.py) and [`counts.py`](counts.py) reproduce the measurements.
- [`raw/`](raw/) contains profile metadata, folded stacks, the diagnostic generated C, diagnostic runner, and raw count JSON.
- W35's patch and paired/fresh timing files are in [W35 evidence](../w35-green-suffix/README.md).

## Next assignment

W37 will prototype the non-recursive suffix probe described above. Its result type must distinguish a completed literal (pixel plus exact reader) from the first missing channel (stage plus bit offset). `go` will handle both arms and retain the existing `finish`/`coldWith` continuation. Prove the helper's result against `MultiLookup.loop`, then prove the green branch of `go_eq`. Measure against W24 on all nine development images, compare directly with W35, and inspect the stack behavior on every holdout. Reject if mixed or any workload class regresses reproducibly.
