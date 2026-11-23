/* Exercises the C API end to end: runtime init, byte marshalling, status
 * classification, and the fall-back predicate.
 *
 * Usage: ctest <file> [<file> ...]
 * Prints one line per file and exits non-zero if any invariant is violated.
 */

#include "lean_webp.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int failures = 0;

static void check(int condition, const char* what) {
  if (!condition) {
    fprintf(stderr, "INVARIANT VIOLATED: %s\n", what);
    failures++;
  }
}

int main(int argc, char** argv) {
  LeanWebPInit();

  /* The fall-back predicate is the safety-critical part of the contract. */
  check(LeanWebPMayFallBack(LEAN_WEBP_NOT_LOSSLESS) == 1,
        "NOT_LOSSLESS must permit falling back");
  check(LeanWebPMayFallBack(LEAN_WEBP_OK) == 0,
        "OK must not be treated as a fall-back case");
  check(LeanWebPMayFallBack(LEAN_WEBP_REJECTED) == 0,
        "REJECTED must never permit falling back");

  for (int i = 1; i < argc; i++) {
    FILE* f = fopen(argv[i], "rb");
    if (f == NULL) { fprintf(stderr, "cannot open %s\n", argv[i]); failures++; continue; }
    fseek(f, 0, SEEK_END);
    long n = ftell(f);
    fseek(f, 0, SEEK_SET);
    uint8_t* buf = (uint8_t*)malloc(n > 0 ? (size_t)n : 1);
    if (buf == NULL || (n > 0 && fread(buf, 1, (size_t)n, f) != (size_t)n)) {
      fprintf(stderr, "cannot read %s\n", argv[i]); failures++; fclose(f); free(buf); continue;
    }
    fclose(f);

    int w = -1, h = -1;
    LeanWebPStatus st = LeanWebPGetInfo(buf, (size_t)n, &w, &h);

    const char* base = strrchr(argv[i], '/');
    printf("%-18s status=%d fallback=%d  %-42s",
           base ? base + 1 : argv[i], (int)st, LeanWebPMayFallBack(st),
           LeanWebPStatusString(st));
    if (st == LEAN_WEBP_OK) {
      printf(" size=%dx%d", w, h);
      check(w >= 1 && w <= 16384 && h >= 1 && h <= 16384,
            "OK must yield in-range dimensions");
    } else {
      check(w == -1 && h == -1, "a non-OK status must not touch the out-params");
    }
    printf("\n");

    /* Decoding is not implemented yet; it must fail closed rather than invite a
     * fall-back to another decoder. */
    uint8_t* pixels = (uint8_t*)0x1;
    LeanWebPStatus dst = LeanWebPDecodeRGBA(buf, (size_t)n, &w, &h, &pixels);
    check(pixels == NULL, "DecodeRGBA must null the output pointer on failure");
    check(LeanWebPMayFallBack(dst) == 0,
          "an incomplete decoder must not report a fall-back-safe status");
    LeanWebPFree(pixels);
    free(buf);
  }

  if (failures == 0) { printf("\nall C API invariants held\n"); return 0; }
  fprintf(stderr, "\n%d invariant failure(s)\n", failures);
  return 1;
}
