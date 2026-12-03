# Privacy

**Proved:** nothing yet; this folder has no specs.

**Not proved (open obligations):**

- *Decoding saves no information anywhere.* The decoder library is a pure function from the
  file's bytes to an image or an error: it has no file, network or other I/O in its type, and the
  build gate rejects `unsafe`, `@[extern]` and `implemented_by` in the decoder. No theorem states
  this.
- *The `webp-verify` command writes only the output file the user names with `-o`.* Not proved;
  the command-line wrapper (`CODE/WebpVerify.lean`) has no specs.
