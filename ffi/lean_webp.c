/* lean_webp.c -- thin glue between the C API and the verified Lean core.
 *
 * Deliberately minimal: this file is unproved, trusted code, so every line here
 * is a line the proofs do not cover. It marshals bytes in, unpacks an integer
 * out, and does no decoding logic of its own. Policy decisions -- in particular
 * which statuses permit falling back to another decoder -- are deferred to the
 * Lean core rather than duplicated here, so they cannot drift from the proofs.
 */

#include "lean_webp.h"

#include <lean/lean.h>
#include <stdlib.h>
#include <string.h>

/* Exported from LeanWebP/FFI.lean. The initialiser's name embeds the Lake
 * package name ("lean-webp" with '-' escaped as "x2d"); if the package is
 * renamed, this fails to link and the fix is here. */
/* Not declared in lean/lean.h, though it is exported by libleanrt. */
extern void lean_initialize_runtime_module(void);

extern uint64_t lean_webp_get_info(lean_object* bytes);
extern uint8_t lean_webp_may_fall_back(uint64_t status);
extern lean_object* initialize_lean_x2dwebp_LeanWebP_FFI(uint8_t builtin,
                                                         lean_object* world);

static int g_initialized = 0;

void LeanWebPInit(void) {
  if (g_initialized) return;
  lean_initialize_runtime_module();
  lean_object* res = initialize_lean_x2dwebp_LeanWebP_FFI(1, lean_io_mk_world());
  if (lean_io_result_is_ok(res)) {
    lean_dec_ref(res);
  } else {
    /* Initialisation failure is not recoverable and must not be swallowed: a
     * caller that proceeded would be calling into an uninitialised runtime. */
    lean_io_result_show_error(res);
    lean_dec_ref(res);
    return;
  }
  lean_io_mark_end_initialization();
  g_initialized = 1;
}

int LeanWebPMayFallBack(LeanWebPStatus status) {
  /* Answered by the verified core, not by a switch here. */
  return lean_webp_may_fall_back((uint64_t)status) ? 1 : 0;
}

const char* LeanWebPStatusString(LeanWebPStatus status) {
  switch (status) {
    case LEAN_WEBP_OK:            return "ok";
    case LEAN_WEBP_NOT_LOSSLESS:  return "not a lossless WebP; try another decoder";
    case LEAN_WEBP_REJECTED:      return "refused; do not pass these bytes on";
  }
  return "unknown status";
}

/* Copy the caller's bytes into a Lean ByteArray. Lean's calling convention takes
 * ownership of the argument, so the callee releases it. */
static lean_object* to_byte_array(const uint8_t* data, size_t size) {
  /* A size this large cannot be a real image, but it is attacker-influenced at
   * this boundary, so it is checked rather than assumed. NULL means refuse. */
  if (lean_alloc_sarray_would_overflow(1, size)) {
    return NULL;
  }
  lean_object* arr = lean_alloc_sarray(1, size, size);
  if (size != 0) {
    memcpy(lean_sarray_cptr(arr), data, size);
  }
  return arr;
}

LeanWebPStatus LeanWebPGetInfo(const uint8_t* data, size_t size,
                               int* width, int* height) {
  if (data == NULL) return LEAN_WEBP_REJECTED;
  LeanWebPInit();
  if (!g_initialized) return LEAN_WEBP_REJECTED;

  lean_object* bytes = to_byte_array(data, size);
  if (bytes == NULL) return LEAN_WEBP_REJECTED;

  const uint64_t packed = lean_webp_get_info(bytes);
  const LeanWebPStatus status = (LeanWebPStatus)(packed & 0xFF);
  if (status == LEAN_WEBP_OK) {
    if (width != NULL) *width = (int)((packed >> 8) & 0xFFFF);
    if (height != NULL) *height = (int)((packed >> 24) & 0xFFFF);
  }
  return status;
}

LeanWebPStatus LeanWebPDecodeRGBA(const uint8_t* data, size_t size,
                                  int* width, int* height, uint8_t** out_rgba) {
  if (out_rgba != NULL) *out_rgba = NULL;
  if (data == NULL || out_rgba == NULL) return LEAN_WEBP_REJECTED;
  LeanWebPInit();
  if (!g_initialized) return LEAN_WEBP_REJECTED;

  /* Pixel decoding is not implemented yet. Returning REJECTED rather than
   * NOT_LOSSLESS matters: a caller following the documented pattern must not be
   * told it is safe to hand a lossless file to another decoder just because this
   * one is incomplete. Fail closed while under construction, too. */
  (void)width;
  (void)height;
  return LEAN_WEBP_REJECTED;
}

void LeanWebPFree(void* ptr) {
  if (ptr != NULL) free(ptr);
}
