# Demo script (about 2 minutes)

A walk-through for showing what `lean-webp` is and what it honestly claims. It
needs the built binary and the reference tools:

```bash
lake build && ./scripts/fetch-reference-tools.sh
```

## 1. The problem (20s)

Messaging apps and image pipelines decode untrusted images automatically, before
anyone clicks. The decoders are old, complex C. CVE-2023-4863 was a heap
out-of-bounds write in libwebp's lossless prefix-code table builder, exploited in
the wild. One sentence: a crafted image's Huffman table claimed more entries than
were allocated, and the decoder wrote past the buffer.

## 2. The decoder refuses the bug class (30s)

```bash
./.lake/build/bin/webp-verify decode tests/attacks/oversubscribed-main-code.webp
```

It is refused:

```
REJECT  invalidHuffman: invalid prefix code: over-subscribed at length 1: 280 codes need more space than the 2 available
        no memory was written outside the decoder's buffers
```

The honest point to make here, not skip: this is not a reproduction of the
libwebp *crash*. That crafted file over-subscribes at length 1, which libwebp also
rejects (its own first-level guard). The actual CVE needed a subtler file that
passes that guard and overflows a second-level table. What matters is **why this
decoder cannot have the bug at all**:

```bash
sed -n '/Property 1/,/Property 2/p' docs/PROOFS.md    # or open PROOFS.md
```

The prefix-code table's size is a *type index*, not a separately computed number,
so there is no second size for a counting pass to get wrong — the gap libwebp's
bug lived in does not exist here. `Proofs.canonical_lookup_in_range` and
`Proofs.kraftWalk_saturates` are the theorems. Machine-checked, no `sorry`:

```bash
./scripts/check-axioms.sh     # 45 theorems, the proofs rest on no planted axioms
```

## 3. A normal image decodes, identically (20s)

```bash
tools/libwebp-1.3.2-src/examples/cwebp -quiet -lossless photo.png -o photo.webp
./.lake/build/bin/webp-verify decode photo.webp -o ours.pam
tools/libwebp-1.3.2-src/examples/dwebp -quiet -pam photo.webp -o ref.pam
cmp ours.pam ref.pam && echo "pixel-identical to libwebp"
```

Agreement with libwebp is a **test** result — say so — and it holds across 1,000+
generated images (`scripts/check-conformance.py`).

## 4. The playground (30s)

```bash
python3 playground/server.py      # then open http://localhost:8017/
```

Click "A normal photo": it decodes and displays. Click "Over-subscribed Huffman":
it is refused with the reason. Drop any `.webp` file. The decoder runs
**server-side** — the real binary, not a browser reimplementation, which the page
says plainly. The "Proved / Tested / Trusted" panel is the whole claim in three
boxes.

## 5. Close on the limits (20s)

- WebP lossless only. Lossy VP8, animation and other formats are refused, not
  decoded.
- Speed is measured, not proved: roughly an order of magnitude slower than
  libwebp, and published unedited.
- The trusted base is Lean's kernel, two compilers, the thin FFI glue and the web
  wrapper. The honest claim is: this removes one well-known bug class from one
  widely attacked decoder. Not "unhackable", and it does not stop spyware.

That honesty is the point of the project, not a disclaimer on it.
