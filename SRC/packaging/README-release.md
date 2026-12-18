# lean-webp: webp-verify

`webp-verify` decodes WebP lossless images. The decoder is written in Lean 4, and its main
guarantees are machine-checked proofs: for example, a crafted file cannot make it use an
over-full decoding table (the bug class behind CVE-2023-4863), and a file declaring a huge image
is refused with `tooLarge`.

## Use

On a Mac: `webp-verify` is a Terminal program, not an app. Double-clicking it in Finder does not
work: macOS says it cannot be opened or is "not an app", even though it is signed with an Apple
Developer ID and notarized by Apple. Open Terminal and run it by its path, for example

```bash
/Volumes/lean-webp/lean-webp/bin/webp-verify decode picture.webp -o picture.png
```

from the opened disk image, or copy the folder to your home folder first
(`ditto /Volumes/lean-webp/lean-webp ~/lean-webp`). The disk image has a `READ ME FIRST.txt` with
these steps.

```bash
bin/webp-verify decode image.webp -o image.png   # decode to a PNG file
bin/webp-verify decode image.webp -o image.pam   # decode to a PAM file
bin/webp-verify decode image.webp                # check only: decode, or say why not
bin/webp-verify info image.webp                  # format and size
bin/webp-verify --help
```

If you installed lean-webp with the Linux `.deb` package or the Windows installer, the
command is on your PATH (on Windows, in a terminal opened after installing): type
`webp-verify` in place of `bin/webp-verify`.

`-o` writes PNG when the file name ends in `.png`, and PAM otherwise. Both are RGBA, 8 bits per
channel, with the alpha not premultiplied. The PNG is uncompressed (about 4 bytes per pixel), so
it is as large as the PAM; any image tool can recompress it. PAM is the same format as libwebp's
`dwebp -pam`, which makes byte-for-byte comparison with libwebp easy. Like `dwebp -o`, `-o`
replaces a file that already exists, but it refuses to write over the input file when `-o`
names it, also by another path or through a symbolic link (a hard link to it is not detected).

## What it decodes

Only **simple WebP lossless** files (a `VP8L` image in a plain RIFF/WEBP container).
Everything else is refused, never decoded:

- lossy WebP (`VP8`);
- extended files (`VP8X`), which includes any WebP with animation, an ICC colour profile, EXIF or
  XMP metadata, even when the image inside is lossless;
- anything that is not a WebP file, and any file that is malformed or declares an image too large
  to decode.

A refusal prints `REJECT  <reason>: <explanation>`.

## Exit codes

| Code | Meaning |
|---|---|
| 0 | Decoded (for `info`: format and size reported) |
| 1 | Usage error, or a file cannot be read or written |
| 2 | Refused: invalid, malicious or unsupported input. Do not pass it to another decoder. |
| 3 | Refused: a lossy VP8 file, which may be passed to another decoder |

## What is proved, and what is not

`LIMITS.md`, next to this file, says what is proved, what holds by construction, what is only
tested (pixel-identical output to libwebp) and what is trusted. The full list of proved
guarantees, with their Lean statements and proofs, is in the source repository:
https://github.com/Beneficial-AI-Foundation/lean-webp (`specs.csv`, `docs/PROOFS.md`).
