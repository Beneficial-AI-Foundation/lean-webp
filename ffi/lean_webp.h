/* lean_webp.h -- verified WebP lossless (VP8L) decoder, C API.
 *
 * This library is a ROUTER, not a replacement for libwebp. It decodes lossless
 * WebP and tells you when a file is something else, so you can keep using your
 * existing decoder for lossy VP8 and for other formats entirely.
 *
 * ---------------------------------------------------------------------------
 * THE ONE THING TO GET RIGHT
 *
 * Results split three ways, and conflating two of them makes your program
 * strictly LESS safe than plain libwebp:
 *
 *   LEAN_WEBP_OK            decoded; pixels and dimensions are filled in.
 *   LEAN_WEBP_NOT_LOSSLESS  not a lossless WebP. Reached without examining any
 *                           VP8L payload byte, so pass it to your other decoder.
 *   LEAN_WEBP_REJECTED      refused. Do NOT pass these bytes to another decoder.
 *
 * The refusal is the product. A crafted lossless file that this library rejects
 * is precisely the file you do not want reaching libwebp. So:
 *
 *     WRONG -- reintroduces the vulnerability this library exists to avoid:
 *         if (status != LEAN_WEBP_OK) { return WebPDecodeRGBA(data, size, &w, &h); }
 *
 *     RIGHT:
 *         switch (status) {
 *           case LEAN_WEBP_OK:           break;
 *           case LEAN_WEBP_NOT_LOSSLESS: pixels = WebPDecodeRGBA(data, size, &w, &h); break;
 *           case LEAN_WEBP_REJECTED:     reject_upload(); break;
 *         }
 *
 *     Or, equivalently, guard the fall-back with the predicate:
 *         if (LeanWebPMayFallBack(status)) { ... other decoder ... }
 *         else if (status != LEAN_WEBP_OK) { reject_upload(); }
 *
 * `LeanWebPMayFallBack` is computed in the verified core from the same error
 * classification the proofs reason about (see LeanWebP/Proofs/FailClosed.lean),
 * not from a hand-written switch in this C layer that could drift from it.
 *
 * ---------------------------------------------------------------------------
 * DIFFERENCE FROM libwebp's NAMING
 *
 * The names echo libwebp, but `LeanWebPGetInfo` does NOT share `WebPGetInfo`'s
 * contract. `WebPGetInfo` returns 1 on success; this returns 0 (LEAN_WEBP_OK) on
 * success, matching the convention of libwebp's own `VP8StatusCode`, where
 * VP8_STATUS_OK is 0. Truthiness is therefore inverted. Do not mechanically
 * substitute one for the other: check the status against the enum by name.
 *
 * ---------------------------------------------------------------------------
 * SCOPE AND TRUST
 *
 * Covers WebP lossless only. Extended containers (VP8X) are REJECTED rather than
 * routed onward, even when they hold a still lossless image, because such a file
 * may wrap a VP8L chunk this version cannot inspect -- routing it would defeat
 * the purpose. That costs conformance on files carrying only metadata.
 *
 * This file and lean_webp.c are thin, unproved, trusted glue. The proofs apply to
 * the Lean core behind them. See LIMITS.md for what is proved, what is tested and
 * what is trusted.
 */

#ifndef LEAN_WEBP_H_
#define LEAN_WEBP_H_

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef enum {
  LEAN_WEBP_OK = 0,
  LEAN_WEBP_NOT_LOSSLESS = 1,
  LEAN_WEBP_REJECTED = 2
} LeanWebPStatus;

/* Initialise the Lean runtime. Call once before any other function.
 * Not thread-safe; call it before spawning threads. Calling it more than once is
 * harmless. */
void LeanWebPInit(void);

/* 1 if and only if `status` is LEAN_WEBP_NOT_LOSSLESS, meaning another decoder
 * may be tried on the same bytes. 0 for OK and for every refusal. */
int LeanWebPMayFallBack(LeanWebPStatus status);

/* Read dimensions without decoding pixels. On LEAN_WEBP_OK, *width and *height
 * are set; otherwise they are left untouched. Either pointer may be NULL.
 *
 * Note the declared dimensions are what the file claims. They are bounded by the
 * format (each side 1..16384) but are not checked against any pixel budget here;
 * LeanWebPDecodeRGBA applies that limit. */
LeanWebPStatus LeanWebPGetInfo(const uint8_t* data, size_t size,
                               int* width, int* height);

/* Decode to RGBA. On LEAN_WEBP_OK, *out_rgba receives a buffer of exactly
 * (*width * *height * 4) bytes which the caller frees with LeanWebPFree, and the
 * dimensions are filled in. On any other status *out_rgba is set to NULL.
 *
 * Images above the pixel limit are refused as LEAN_WEBP_REJECTED before any
 * pixel buffer is allocated. */
LeanWebPStatus LeanWebPDecodeRGBA(const uint8_t* data, size_t size,
                                  int* width, int* height, uint8_t** out_rgba);

/* Free a buffer returned by LeanWebPDecodeRGBA. NULL is accepted. */
void LeanWebPFree(void* ptr);

/* Static, human-readable name of a status. Never NULL. */
const char* LeanWebPStatusString(LeanWebPStatus status);

#ifdef __cplusplus
}
#endif

#endif /* LEAN_WEBP_H_ */
