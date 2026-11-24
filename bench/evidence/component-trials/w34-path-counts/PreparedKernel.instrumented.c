// Lean compiler output
// Module: LeanWebP.Decoder.Fast.PreparedKernel
// Imports: public import Init public meta import Init public import LeanWebP.Decoder.Fast.MultiLookup public import LeanWebP.Decoder.WideSymbol
#include <lean/lean.h>
#include <stdio.h>
#include <stdlib.h>
static unsigned long long w34_hit, w34_miss_alpha, w34_miss_blue, w34_miss_red, w34_miss_green, w34_span_end, w34_refill, w34_refill_success, w34_refill_fallback;
static void w34_report(void) { fprintf(stderr, "W34_COUNTS hit=%llu miss_alpha=%llu miss_blue=%llu miss_red=%llu miss_green=%llu span_end=%llu refill_checks=%llu refill_success=%llu refill_fallback=%llu\n", w34_hit, w34_miss_alpha, w34_miss_blue, w34_miss_red, w34_miss_green, w34_span_end, w34_refill, w34_refill_success, w34_refill_fallback); }
__attribute__((constructor)) static void w34_register(void) { atexit(w34_report); }
#if defined(__clang__)
#pragma clang diagnostic ignored "-Wunused-parameter"
#pragma clang diagnostic ignored "-Wunused-label"
#elif defined(__GNUC__) && !defined(__CLANG__)
#pragma GCC diagnostic ignored "-Wunused-parameter"
#pragma GCC diagnostic ignored "-Wunused-label"
#pragma GCC diagnostic ignored "-Wunused-but-set-variable"
#endif
#ifdef __cplusplus
extern "C" {
#endif
lean_object* lean_array_fset(lean_object*, lean_object*, lean_object*);
lean_object* lp_lean_x2dwebp_LeanWebP_Fast_ColorCache_insert(lean_object*, lean_object*, uint32_t);
lean_object* lean_nat_add(lean_object*, lean_object*);
lean_object* lean_nat_shiftr(lean_object*, lean_object*);
uint8_t lean_nat_dec_le(lean_object*, lean_object*);
lean_object* lp_lean_x2dwebp_LeanWebP_Fast_MultiLookup_loop___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
uint8_t lean_byte_array_fget(lean_object*, lean_object*);
uint64_t lean_uint8_to_uint64(uint8_t);
uint64_t lean_uint64_shift_left(uint64_t, uint64_t);
uint64_t lean_uint64_lor(uint64_t, uint64_t);
lean_object* lean_nat_mod(lean_object*, lean_object*);
uint32_t lean_uint32_of_nat(lean_object*);
lean_object* lp_lean_x2dwebp_LeanWebP_Lz77_prefixValue___redArg(lean_object*, lean_object*, lean_object*);
lean_object* lp_lean_x2dwebp_LeanWebP_WideSymbol_fresh___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* lp_lean_x2dwebp_LeanWebP_Lz77_planeCodeToDistance___redArg(lean_object*, lean_object*);
uint8_t lean_nat_dec_le(lean_object*, lean_object*);
lean_object* lp_lean_x2dwebp_LeanWebP_WordCopy_copy___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* lp_lean_x2dwebp_LeanWebP_Fast_RunSlots_insertRun___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
uint32_t lean_uint32_shift_left(uint32_t, uint32_t);
uint32_t lean_uint32_lor(uint32_t, uint32_t);
uint8_t lean_uint32_dec_eq(uint32_t, uint32_t);
uint32_t lean_uint32_mod(uint32_t, uint32_t);
uint32_t lean_uint32_add(uint32_t, uint32_t);
uint32_t lean_uint32_shift_right(uint32_t, uint32_t);
lean_object* lean_uint32_to_nat(uint32_t);
lean_object* lp_lean_x2dwebp_LeanWebP_Lookup8_advance___redArg(lean_object*, lean_object*);
lean_object* lp_lean_x2dwebp_LeanWebP_WideSymbol_resolve___redArg(lean_object*, lean_object*, uint64_t, lean_object*);
uint8_t lean_nat_dec_lt(lean_object*, lean_object*);
uint64_t lean_uint32_to_uint64(uint32_t);
uint64_t lean_uint64_shift_right(uint64_t, uint64_t);
uint8_t lean_uint64_to_uint8(uint64_t);
size_t lean_uint8_to_usize(uint8_t);
size_t lean_usize_shift_left(size_t, size_t);
uint8_t lean_byte_array_uget(lean_object*, size_t);
size_t lean_usize_add(size_t, size_t);
uint32_t lean_uint8_to_uint32(uint8_t);
uint8_t lean_uint32_dec_lt(uint32_t, uint32_t);
uint8_t lean_uint32_dec_le(uint32_t, uint32_t);
lean_object* lean_nat_sub(lean_object*, lean_object*);
uint32_t lean_uint32_sub(uint32_t, uint32_t);
uint32_t lp_lean_x2dwebp_LeanWebP_ColorCache_lookup___redArg(lean_object*, lean_object*);
lean_object* lp_lean_x2dwebp_LeanWebP_classifyGreen___redArg(lean_object*);
lean_object* lean_array_get_size(lean_object*);
lean_object* lean_array_fget_borrowed(lean_object*, lean_object*);
uint8_t lean_nat_dec_eq(lean_object*, lean_object*);
lean_object* lean_nat_mul(lean_object*, lean_object*);
lean_object* lean_nat_div(lean_object*, lean_object*);
lean_object* lean_obj_tag_nat(lean_object*);
lean_object* lean_nat_pow(lean_object*, lean_object*);
lean_object* lp_lean_x2dwebp_LeanWebP_Fast_LookupPixels_decodeWith___at___00LeanWebP_Fast_LiteralBurst_decode_spec__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* lp_lean_x2dwebp_LeanWebP_BitReader_bitsRemaining___redArg(lean_object*);
lean_object* lp_lean_x2dwebp_LeanWebP_Fast_MultiLookup_prepareWith___at___00LeanWebP_Fast_MultiLookup_prepare_spec__0___redArg(lean_object*, lean_object*, lean_object*);
lean_object* lean_nat_shiftl(lean_object*, lean_object*);
lean_object* lp_lean_x2dwebp_LeanWebP_greenAlphabetSize(lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_cursor___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_cursor___redArg___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_cursor(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_cursor___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorIdx___impl(lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorIdx___impl___boxed(lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorElim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorElim(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorElim___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_green_elim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_green_elim(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_red_elim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_red_elim(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_blue_elim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_blue_elim(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_alpha_elim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_alpha_elim(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_run_elim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_run_elim(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint32_t lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_machineEntry___redArg(lean_object*, lean_object*, uint8_t);
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_machineEntry___redArg___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint32_t lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_machineEntry(lean_object*, lean_object*, lean_object*, uint8_t);
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_machineEntry___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_wordKey(uint64_t, uint32_t, uint32_t);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_wordKey___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint32_t lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_alignment___redArg(lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_alignment___redArg___boxed(lean_object*);
LEAN_EXPORT uint32_t lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_alignment(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_alignment___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withToken___redArg(lean_object*, lean_object*, uint64_t, uint32_t, uint32_t, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withToken___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withToken(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, uint64_t, lean_object*, uint32_t, lean_object*, uint32_t, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withToken___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_ctor_object lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 0}, .m_objs = {((lean_object*)(((size_t)(3) << 1) | 1))}};
static const lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__0 = (const lean_object*)&lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__0_value;
static const lean_string_object lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 58, .m_capacity = 58, .m_length = 57, .m_data = "a backward reference points before the start of the image"};
static const lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__1 = (const lean_object*)&lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__1_value;
static const lean_ctor_object lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 8}, .m_objs = {((lean_object*)&lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__1_value)}};
static const lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__2 = (const lean_object*)&lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__2_value;
static const lean_ctor_object lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__3_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 0}, .m_objs = {((lean_object*)&lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__2_value)}};
static const lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__3 = (const lean_object*)&lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__3_value;
static const lean_string_object lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__4_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 58, .m_capacity = 58, .m_length = 57, .m_data = "a backward reference would copy past the end of the image"};
static const lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__4 = (const lean_object*)&lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__4_value;
static const lean_ctor_object lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__5_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 8}, .m_objs = {((lean_object*)&lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__4_value)}};
static const lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__5 = (const lean_object*)&lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__5_value;
static const lean_ctor_object lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__6_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 0}, .m_objs = {((lean_object*)&lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__5_value)}};
static const lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__6 = (const lean_object*)&lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__6_value;
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_firstAt___redArg(lean_object*, lean_object*, uint64_t, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_firstAt___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_firstAt(lean_object*, lean_object*, lean_object*, lean_object*, uint64_t, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_firstAt___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__9_splitter___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__9_splitter(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__9_splitter___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__7_splitter___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__7_splitter(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__7_splitter___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__1_splitter___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__1_splitter(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__1_splitter___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__3_splitter___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__3_splitter(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__3_splitter___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__5_splitter___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__5_splitter(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__5_splitter___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__9_splitter___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__9_splitter(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__9_splitter___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__7_splitter___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__7_splitter(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__7_splitter___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__1_splitter___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__1_splitter(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__1_splitter___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__3_splitter___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__3_splitter(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__3_splitter___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__5_splitter___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__5_splitter(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__5_splitter___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_spanStop(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_spanStop___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_tileSide(lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_tileSide___boxed(lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_spanWithSide(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_spanWithSide___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_PreparedSelector_select_match__1_splitter___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_PreparedSelector_select_match__1_splitter(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withSelectedGroup___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withSelectedGroup___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withSelectedGroup(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withSelectedGroup___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_withGroup___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_withGroup___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_withGroup(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_withGroup___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withSpan___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withSpan___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withSpan(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withSpan___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___redArg___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 70, .m_capacity = 70, .m_length = 69, .m_data = "the entropy image names a prefix code group the stream did not supply"};
static const lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___redArg___closed__0 = (const lean_object*)&lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___redArg___closed__0_value;
static const lean_ctor_object lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___redArg___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 7}, .m_objs = {((lean_object*)&lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___redArg___closed__0_value)}};
static const lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___redArg___closed__1 = (const lean_object*)&lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___redArg___closed__1_value;
static const lean_ctor_object lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___redArg___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 0}, .m_objs = {((lean_object*)&lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___redArg___closed__1_value)}};
static const lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___redArg___closed__2 = (const lean_object*)&lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___redArg___closed__2_value;
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, uint64_t, uint32_t, uint32_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, uint64_t, lean_object*, uint32_t, lean_object*, uint32_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___boxed(lean_object**);
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_run___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_run___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_run(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_run___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_MultiLookup_decodeWith___at___00LeanWebP_Fast_PreparedKernel_decodeAbsent_spec__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_MultiLookup_decodeWith___at___00LeanWebP_Fast_PreparedKernel_decodeAbsent_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_decodeAbsent(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_decodeAbsent___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_cursor___redArg(lean_object* v_r_1_, lean_object* v_off_2_){
_start:
{
lean_object* v___x_3_; 
v___x_3_ = lp_lean_x2dwebp_LeanWebP_Lookup8_advance___redArg(v_r_1_, v_off_2_);
return v___x_3_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_cursor___redArg___boxed(lean_object* v_r_4_, lean_object* v_off_5_){
_start:
{
lean_object* v_res_6_; 
v_res_6_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_cursor___redArg(v_r_4_, v_off_5_);
lean_dec(v_off_5_);
return v_res_6_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_cursor(lean_object* v_b_7_, lean_object* v_r_8_, lean_object* v_hr_9_, lean_object* v_off_10_, lean_object* v_ho_11_){
_start:
{
lean_object* v___x_12_; 
v___x_12_ = lp_lean_x2dwebp_LeanWebP_Lookup8_advance___redArg(v_r_8_, v_off_10_);
return v___x_12_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_cursor___boxed(lean_object* v_b_13_, lean_object* v_r_14_, lean_object* v_hr_15_, lean_object* v_off_16_, lean_object* v_ho_17_){
_start:
{
lean_object* v_res_18_; 
v_res_18_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_cursor(v_b_13_, v_r_14_, v_hr_15_, v_off_16_, v_ho_17_);
lean_dec(v_off_16_);
lean_dec_ref(v_b_13_);
return v_res_18_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorIdx___impl(lean_object* v_x_19_){
_start:
{
lean_object* v___x_20_; 
v___x_20_ = lean_obj_tag_nat(v_x_19_);
return v___x_20_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorIdx___impl___boxed(lean_object* v_x_21_){
_start:
{
lean_object* v_res_22_; 
v_res_22_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorIdx___impl(v_x_21_);
lean_dec(v_x_21_);
return v_res_22_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorElim___redArg(lean_object* v_t_23_, lean_object* v_k_24_){
_start:
{
switch(lean_obj_tag(v_t_23_))
{
case 0:
{
return v_k_24_;
}
case 1:
{
uint32_t v_g_25_; lean_object* v___x_26_; lean_object* v___x_27_; 
v_g_25_ = lean_ctor_get_uint32(v_t_23_, 0);
lean_dec_ref_known(v_t_23_, 0);
v___x_26_ = lean_box_uint32(v_g_25_);
v___x_27_ = lean_apply_1(v_k_24_, v___x_26_);
return v___x_27_;
}
case 2:
{
uint32_t v_g_28_; lean_object* v_r_29_; lean_object* v___x_30_; lean_object* v___x_31_; 
v_g_28_ = lean_ctor_get_uint32(v_t_23_, sizeof(void*)*1);
v_r_29_ = lean_ctor_get(v_t_23_, 0);
lean_inc(v_r_29_);
lean_dec_ref_known(v_t_23_, 1);
v___x_30_ = lean_box_uint32(v_g_28_);
v___x_31_ = lean_apply_2(v_k_24_, v___x_30_, v_r_29_);
return v___x_31_;
}
case 3:
{
uint32_t v_g_32_; lean_object* v_r_33_; lean_object* v_b_34_; lean_object* v___x_35_; lean_object* v___x_36_; 
v_g_32_ = lean_ctor_get_uint32(v_t_23_, sizeof(void*)*2);
v_r_33_ = lean_ctor_get(v_t_23_, 0);
lean_inc(v_r_33_);
v_b_34_ = lean_ctor_get(v_t_23_, 1);
lean_inc(v_b_34_);
lean_dec_ref_known(v_t_23_, 2);
v___x_35_ = lean_box_uint32(v_g_32_);
v___x_36_ = lean_apply_3(v_k_24_, v___x_35_, v_r_33_, v_b_34_);
return v___x_36_;
}
default: 
{
lean_object* v_sym_37_; lean_object* v___x_38_; 
v_sym_37_ = lean_ctor_get(v_t_23_, 0);
lean_inc(v_sym_37_);
lean_dec_ref_known(v_t_23_, 1);
v___x_38_ = lean_apply_2(v_k_24_, v_sym_37_, lean_box(0));
return v___x_38_;
}
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorElim(lean_object* v_motive_39_, lean_object* v_ctorIdx_40_, lean_object* v_t_41_, lean_object* v_h_42_, lean_object* v_k_43_){
_start:
{
lean_object* v___x_44_; 
v___x_44_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorElim___redArg(v_t_41_, v_k_43_);
return v___x_44_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorElim___boxed(lean_object* v_motive_45_, lean_object* v_ctorIdx_46_, lean_object* v_t_47_, lean_object* v_h_48_, lean_object* v_k_49_){
_start:
{
lean_object* v_res_50_; 
v_res_50_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorElim(v_motive_45_, v_ctorIdx_46_, v_t_47_, v_h_48_, v_k_49_);
lean_dec(v_ctorIdx_46_);
return v_res_50_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_green_elim___redArg(lean_object* v_t_51_, lean_object* v_green_52_){
_start:
{
lean_object* v___x_53_; 
v___x_53_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorElim___redArg(v_t_51_, v_green_52_);
return v___x_53_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_green_elim(lean_object* v_motive_54_, lean_object* v_t_55_, lean_object* v_h_56_, lean_object* v_green_57_){
_start:
{
lean_object* v___x_58_; 
v___x_58_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorElim___redArg(v_t_55_, v_green_57_);
return v___x_58_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_red_elim___redArg(lean_object* v_t_59_, lean_object* v_red_60_){
_start:
{
lean_object* v___x_61_; 
v___x_61_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorElim___redArg(v_t_59_, v_red_60_);
return v___x_61_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_red_elim(lean_object* v_motive_62_, lean_object* v_t_63_, lean_object* v_h_64_, lean_object* v_red_65_){
_start:
{
lean_object* v___x_66_; 
v___x_66_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorElim___redArg(v_t_63_, v_red_65_);
return v___x_66_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_blue_elim___redArg(lean_object* v_t_67_, lean_object* v_blue_68_){
_start:
{
lean_object* v___x_69_; 
v___x_69_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorElim___redArg(v_t_67_, v_blue_68_);
return v___x_69_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_blue_elim(lean_object* v_motive_70_, lean_object* v_t_71_, lean_object* v_h_72_, lean_object* v_blue_73_){
_start:
{
lean_object* v___x_74_; 
v___x_74_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorElim___redArg(v_t_71_, v_blue_73_);
return v___x_74_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_alpha_elim___redArg(lean_object* v_t_75_, lean_object* v_alpha_76_){
_start:
{
lean_object* v___x_77_; 
v___x_77_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorElim___redArg(v_t_75_, v_alpha_76_);
return v___x_77_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_alpha_elim(lean_object* v_motive_78_, lean_object* v_t_79_, lean_object* v_h_80_, lean_object* v_alpha_81_){
_start:
{
lean_object* v___x_82_; 
v___x_82_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorElim___redArg(v_t_79_, v_alpha_81_);
return v___x_82_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_run_elim___redArg(lean_object* v_t_83_, lean_object* v_run_84_){
_start:
{
lean_object* v___x_85_; 
v___x_85_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorElim___redArg(v_t_83_, v_run_84_);
return v___x_85_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_run_elim(lean_object* v_motive_86_, lean_object* v_t_87_, lean_object* v_h_88_, lean_object* v_run_89_){
_start:
{
lean_object* v___x_90_; 
v___x_90_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_Stage_ctorElim___redArg(v_t_87_, v_run_89_);
return v___x_90_;
}
}
LEAN_EXPORT uint32_t lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_machineEntry___redArg(lean_object* v_pc_91_, lean_object* v_t_92_, uint8_t v_key_93_){
_start:
{
if (lean_obj_tag(v_t_92_) == 0)
{
if (lean_obj_tag(v_pc_91_) == 0)
{
lean_object* v_s_94_; lean_object* v___x_95_; uint8_t v___x_96_; 
v_s_94_ = lean_ctor_get(v_pc_91_, 0);
v___x_95_ = lean_unsigned_to_nat(268435456u);
v___x_96_ = lean_nat_dec_lt(v_s_94_, v___x_95_);
if (v___x_96_ == 0)
{
uint32_t v___x_97_; 
v___x_97_ = 65535;
return v___x_97_;
}
else
{
uint32_t v___x_98_; uint32_t v___x_99_; uint32_t v___x_100_; 
v___x_98_ = lean_uint32_of_nat(v_s_94_);
v___x_99_ = 4;
v___x_100_ = lean_uint32_shift_left(v___x_98_, v___x_99_);
return v___x_100_;
}
}
else
{
uint32_t v___x_101_; 
v___x_101_ = 65535;
return v___x_101_;
}
}
else
{
lean_object* v_val_102_; size_t v___x_103_; size_t v___x_104_; size_t v_i_105_; uint8_t v_a_106_; size_t v___x_107_; uint8_t v_b_108_; uint32_t v___x_109_; uint32_t v___x_110_; uint32_t v___x_111_; uint32_t v___x_112_; uint32_t v_packed_113_; uint32_t v___x_114_; uint8_t v___x_115_; 
v_val_102_ = lean_ctor_get(v_t_92_, 0);
v___x_103_ = lean_uint8_to_usize(v_key_93_);
v___x_104_ = ((size_t)1ULL);
v_i_105_ = lean_usize_shift_left(v___x_103_, v___x_104_);
v_a_106_ = lean_byte_array_uget(v_val_102_, v_i_105_);
v___x_107_ = lean_usize_add(v_i_105_, v___x_104_);
v_b_108_ = lean_byte_array_uget(v_val_102_, v___x_107_);
v___x_109_ = lean_uint8_to_uint32(v_a_106_);
v___x_110_ = lean_uint8_to_uint32(v_b_108_);
v___x_111_ = 8;
v___x_112_ = lean_uint32_shift_left(v___x_110_, v___x_111_);
v_packed_113_ = lean_uint32_add(v___x_109_, v___x_112_);
v___x_114_ = 0;
v___x_115_ = lean_uint32_dec_eq(v_packed_113_, v___x_114_);
if (v___x_115_ == 0)
{
return v_packed_113_;
}
else
{
uint32_t v___x_116_; 
v___x_116_ = 65535;
return v___x_116_;
}
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_machineEntry___redArg___boxed(lean_object* v_pc_117_, lean_object* v_t_118_, lean_object* v_key_119_){
_start:
{
uint8_t v_key_boxed_120_; uint32_t v_res_121_; lean_object* v_r_122_; 
v_key_boxed_120_ = lean_unbox(v_key_119_);
v_res_121_ = lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_machineEntry___redArg(v_pc_117_, v_t_118_, v_key_boxed_120_);
lean_dec(v_t_118_);
lean_dec_ref(v_pc_117_);
v_r_122_ = lean_box_uint32(v_res_121_);
return v_r_122_;
}
}
LEAN_EXPORT uint32_t lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_machineEntry(lean_object* v_n_123_, lean_object* v_pc_124_, lean_object* v_t_125_, uint8_t v_key_126_){
_start:
{
if (lean_obj_tag(v_t_125_) == 0)
{
if (lean_obj_tag(v_pc_124_) == 0)
{
lean_object* v_s_127_; lean_object* v___x_128_; uint8_t v___x_129_; 
v_s_127_ = lean_ctor_get(v_pc_124_, 0);
v___x_128_ = lean_unsigned_to_nat(268435456u);
v___x_129_ = lean_nat_dec_lt(v_s_127_, v___x_128_);
if (v___x_129_ == 0)
{
uint32_t v___x_130_; 
v___x_130_ = 65535;
return v___x_130_;
}
else
{
uint32_t v___x_131_; uint32_t v___x_132_; uint32_t v___x_133_; 
v___x_131_ = lean_uint32_of_nat(v_s_127_);
v___x_132_ = 4;
v___x_133_ = lean_uint32_shift_left(v___x_131_, v___x_132_);
return v___x_133_;
}
}
else
{
uint32_t v___x_134_; 
v___x_134_ = 65535;
return v___x_134_;
}
}
else
{
lean_object* v_val_135_; size_t v___x_136_; size_t v___x_137_; size_t v_i_138_; uint8_t v_a_139_; size_t v___x_140_; uint8_t v_b_141_; uint32_t v___x_142_; uint32_t v___x_143_; uint32_t v___x_144_; uint32_t v___x_145_; uint32_t v_packed_146_; uint32_t v___x_147_; uint8_t v___x_148_; 
v_val_135_ = lean_ctor_get(v_t_125_, 0);
v___x_136_ = lean_uint8_to_usize(v_key_126_);
v___x_137_ = ((size_t)1ULL);
v_i_138_ = lean_usize_shift_left(v___x_136_, v___x_137_);
v_a_139_ = lean_byte_array_uget(v_val_135_, v_i_138_);
v___x_140_ = lean_usize_add(v_i_138_, v___x_137_);
v_b_141_ = lean_byte_array_uget(v_val_135_, v___x_140_);
v___x_142_ = lean_uint8_to_uint32(v_a_139_);
v___x_143_ = lean_uint8_to_uint32(v_b_141_);
v___x_144_ = 8;
v___x_145_ = lean_uint32_shift_left(v___x_143_, v___x_144_);
v_packed_146_ = lean_uint32_add(v___x_142_, v___x_145_);
v___x_147_ = 0;
v___x_148_ = lean_uint32_dec_eq(v_packed_146_, v___x_147_);
if (v___x_148_ == 0)
{
return v_packed_146_;
}
else
{
uint32_t v___x_149_; 
v___x_149_ = 65535;
return v___x_149_;
}
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_machineEntry___boxed(lean_object* v_n_150_, lean_object* v_pc_151_, lean_object* v_t_152_, lean_object* v_key_153_){
_start:
{
uint8_t v_key_boxed_154_; uint32_t v_res_155_; lean_object* v_r_156_; 
v_key_boxed_154_ = lean_unbox(v_key_153_);
v_res_155_ = lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_machineEntry(v_n_150_, v_pc_151_, v_t_152_, v_key_boxed_154_);
lean_dec(v_t_152_);
lean_dec_ref(v_pc_151_);
lean_dec(v_n_150_);
v_r_156_ = lean_box_uint32(v_res_155_);
return v_r_156_;
}
}
LEAN_EXPORT uint8_t lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_wordKey(uint64_t v_word_157_, uint32_t v_align_158_, uint32_t v_off_159_){
_start:
{
uint32_t v___x_160_; uint64_t v___x_161_; uint64_t v___x_162_; uint8_t v___x_163_; 
v___x_160_ = lean_uint32_add(v_align_158_, v_off_159_);
v___x_161_ = lean_uint32_to_uint64(v___x_160_);
v___x_162_ = lean_uint64_shift_right(v_word_157_, v___x_161_);
v___x_163_ = lean_uint64_to_uint8(v___x_162_);
return v___x_163_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_wordKey___boxed(lean_object* v_word_164_, lean_object* v_align_165_, lean_object* v_off_166_){
_start:
{
uint64_t v_word_boxed_167_; uint32_t v_align_boxed_168_; uint32_t v_off_boxed_169_; uint8_t v_res_170_; lean_object* v_r_171_; 
v_word_boxed_167_ = lean_unbox_uint64(v_word_164_);
lean_dec_ref(v_word_164_);
v_align_boxed_168_ = lean_unbox_uint32(v_align_165_);
lean_dec(v_align_165_);
v_off_boxed_169_ = lean_unbox_uint32(v_off_166_);
lean_dec(v_off_166_);
v_res_170_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_wordKey(v_word_boxed_167_, v_align_boxed_168_, v_off_boxed_169_);
v_r_171_ = lean_box(v_res_170_);
return v_r_171_;
}
}
LEAN_EXPORT uint32_t lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_alignment___redArg(lean_object* v_r_172_){
_start:
{
lean_object* v_pos_173_; lean_object* v___x_174_; lean_object* v___x_175_; uint32_t v___x_176_; 
v_pos_173_ = lean_ctor_get(v_r_172_, 2);
v___x_174_ = lean_unsigned_to_nat(8u);
v___x_175_ = lean_nat_mod(v_pos_173_, v___x_174_);
v___x_176_ = lean_uint32_of_nat(v___x_175_);
lean_dec(v___x_175_);
return v___x_176_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_alignment___redArg___boxed(lean_object* v_r_177_){
_start:
{
uint32_t v_res_178_; lean_object* v_r_179_; 
v_res_178_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_alignment___redArg(v_r_177_);
lean_dec_ref(v_r_177_);
v_r_179_ = lean_box_uint32(v_res_178_);
return v_r_179_;
}
}
LEAN_EXPORT uint32_t lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_alignment(lean_object* v_b_180_, lean_object* v_r_181_){
_start:
{
lean_object* v_pos_182_; lean_object* v___x_183_; lean_object* v___x_184_; uint32_t v___x_185_; 
v_pos_182_ = lean_ctor_get(v_r_181_, 2);
v___x_183_ = lean_unsigned_to_nat(8u);
v___x_184_ = lean_nat_mod(v_pos_182_, v___x_183_);
v___x_185_ = lean_uint32_of_nat(v___x_184_);
lean_dec(v___x_184_);
return v___x_185_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_alignment___boxed(lean_object* v_b_186_, lean_object* v_r_187_){
_start:
{
uint32_t v_res_188_; lean_object* v_r_189_; 
v_res_188_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_alignment(v_b_186_, v_r_187_);
lean_dec_ref(v_r_187_);
lean_dec_ref(v_b_186_);
v_r_189_ = lean_box_uint32(v_res_188_);
return v_r_189_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withToken___redArg(lean_object* v_g_190_, lean_object* v_cache_191_, uint64_t v_word_192_, uint32_t v_al_193_, uint32_t v_off_194_, lean_object* v_miss_195_, lean_object* v_hit_196_){
_start:
{
uint32_t v___y_198_; uint32_t v___y_199_; uint32_t v___y_200_; uint32_t v___y_201_; uint32_t v___y_202_; uint32_t v___y_203_; uint32_t v___y_204_; lean_object* v_tables_233_; lean_object* v_codes_234_; lean_object* v_green_235_; lean_object* v_red_236_; lean_object* v_blue_237_; lean_object* v_alpha_238_; uint32_t v___y_240_; uint32_t v___y_241_; uint32_t v___y_242_; uint32_t v___y_243_; uint32_t v___y_244_; uint32_t v___y_245_; uint32_t v___y_282_; uint32_t v___y_283_; uint32_t v___y_284_; uint32_t v___y_285_; uint32_t v___y_286_; uint32_t v___y_321_; 
v_tables_233_ = lean_ctor_get(v_g_190_, 1);
v_codes_234_ = lean_ctor_get(v_g_190_, 0);
v_green_235_ = lean_ctor_get(v_tables_233_, 0);
v_red_236_ = lean_ctor_get(v_tables_233_, 1);
v_blue_237_ = lean_ctor_get(v_tables_233_, 2);
v_alpha_238_ = lean_ctor_get(v_tables_233_, 3);
if (lean_obj_tag(v_green_235_) == 0)
{
lean_object* v_green_373_; 
v_green_373_ = lean_ctor_get(v_codes_234_, 0);
if (lean_obj_tag(v_green_373_) == 0)
{
lean_object* v_s_374_; lean_object* v___x_375_; uint8_t v___x_376_; 
v_s_374_ = lean_ctor_get(v_green_373_, 0);
v___x_375_ = lean_unsigned_to_nat(268435456u);
v___x_376_ = lean_nat_dec_lt(v_s_374_, v___x_375_);
if (v___x_376_ == 0)
{
uint32_t v___x_377_; 
v___x_377_ = 65535;
v___y_321_ = v___x_377_;
goto v___jp_320_;
}
else
{
uint32_t v___x_378_; uint32_t v___x_379_; uint32_t v___x_380_; 
v___x_378_ = lean_uint32_of_nat(v_s_374_);
v___x_379_ = 4;
v___x_380_ = lean_uint32_shift_left(v___x_378_, v___x_379_);
v___y_321_ = v___x_380_;
goto v___jp_320_;
}
}
else
{
uint32_t v___x_381_; 
v___x_381_ = 65535;
v___y_321_ = v___x_381_;
goto v___jp_320_;
}
}
else
{
lean_object* v_val_382_; uint32_t v___x_383_; uint64_t v___x_384_; uint64_t v___x_385_; uint8_t v___x_386_; size_t v___x_387_; size_t v___x_388_; size_t v_i_389_; uint8_t v_a_390_; size_t v___x_391_; uint8_t v_b_392_; uint32_t v___x_393_; uint32_t v___x_394_; uint32_t v___x_395_; uint32_t v___x_396_; uint32_t v_packed_397_; uint32_t v___x_398_; uint8_t v___x_399_; 
v_val_382_ = lean_ctor_get(v_green_235_, 0);
v___x_383_ = lean_uint32_add(v_al_193_, v_off_194_);
v___x_384_ = lean_uint32_to_uint64(v___x_383_);
v___x_385_ = lean_uint64_shift_right(v_word_192_, v___x_384_);
v___x_386_ = lean_uint64_to_uint8(v___x_385_);
v___x_387_ = lean_uint8_to_usize(v___x_386_);
v___x_388_ = ((size_t)1ULL);
v_i_389_ = lean_usize_shift_left(v___x_387_, v___x_388_);
v_a_390_ = lean_byte_array_uget(v_val_382_, v_i_389_);
v___x_391_ = lean_usize_add(v_i_389_, v___x_388_);
v_b_392_ = lean_byte_array_uget(v_val_382_, v___x_391_);
v___x_393_ = lean_uint8_to_uint32(v_a_390_);
v___x_394_ = lean_uint8_to_uint32(v_b_392_);
v___x_395_ = 8;
v___x_396_ = lean_uint32_shift_left(v___x_394_, v___x_395_);
v_packed_397_ = lean_uint32_add(v___x_393_, v___x_396_);
v___x_398_ = 0;
v___x_399_ = lean_uint32_dec_eq(v_packed_397_, v___x_398_);
if (v___x_399_ == 0)
{
v___y_321_ = v_packed_397_;
goto v___jp_320_;
}
else
{
uint32_t v___x_400_; 
v___x_400_ = 65535;
v___y_321_ = v___x_400_;
goto v___jp_320_;
}
}
v___jp_197_:
{
uint8_t v___x_205_; 
v___x_205_ = lean_uint32_dec_eq(v___y_204_, v___y_201_);
if (v___x_205_ == 0)
{
uint32_t v___x_206_; uint32_t v_o4_207_; uint32_t v___x_208_; uint32_t v___x_209_; uint32_t v___x_210_; uint32_t v___x_211_; uint32_t v___x_212_; uint32_t v___x_213_; uint32_t v___x_214_; uint32_t v___x_215_; uint32_t v___x_216_; uint32_t v___x_217_; uint32_t v___x_218_; uint32_t v___x_219_; uint32_t v_px_220_; lean_object* v___x_221_; lean_object* v___x_222_; lean_object* v___x_223_; 
lean_dec(v_miss_195_);
v___x_206_ = lean_uint32_mod(v___y_204_, v___y_203_);
v_o4_207_ = lean_uint32_add(v___y_199_, v___x_206_);
v___x_208_ = 4;
v___x_209_ = lean_uint32_shift_right(v___y_204_, v___x_208_);
v___x_210_ = 24;
v___x_211_ = lean_uint32_shift_left(v___x_209_, v___x_210_);
v___x_212_ = lean_uint32_shift_right(v___y_200_, v___x_208_);
v___x_213_ = lean_uint32_shift_left(v___x_212_, v___y_203_);
v___x_214_ = lean_uint32_lor(v___x_211_, v___x_213_);
v___x_215_ = lean_uint32_shift_right(v___y_202_, v___x_208_);
v___x_216_ = 8;
v___x_217_ = lean_uint32_shift_left(v___x_215_, v___x_216_);
v___x_218_ = lean_uint32_lor(v___x_214_, v___x_217_);
v___x_219_ = lean_uint32_shift_right(v___y_198_, v___x_208_);
v_px_220_ = lean_uint32_lor(v___x_218_, v___x_219_);
v___x_221_ = lean_box_uint32(v_px_220_);
v___x_222_ = lean_box_uint32(v_o4_207_);
v___x_223_ = lean_apply_4(v_hit_196_, v___x_221_, v___x_222_, lean_box(0), lean_box(0));
return v___x_223_;
}
else
{
lean_object* v___x_224_; uint32_t v___x_225_; uint32_t v___x_226_; uint32_t v___x_227_; lean_object* v___x_228_; uint32_t v___x_229_; lean_object* v___x_230_; lean_object* v___x_231_; lean_object* v___x_232_; 
lean_dec(v_hit_196_);
v___x_224_ = lean_uint32_to_nat(v___y_199_);
v___x_225_ = 4;
v___x_226_ = lean_uint32_shift_right(v___y_202_, v___x_225_);
v___x_227_ = lean_uint32_shift_right(v___y_200_, v___x_225_);
v___x_228_ = lean_uint32_to_nat(v___x_227_);
v___x_229_ = lean_uint32_shift_right(v___y_198_, v___x_225_);
v___x_230_ = lean_uint32_to_nat(v___x_229_);
v___x_231_ = lean_alloc_ctor(3, 2, 4);
lean_ctor_set(v___x_231_, 0, v___x_228_);
lean_ctor_set(v___x_231_, 1, v___x_230_);
lean_ctor_set_uint32(v___x_231_, sizeof(void*)*2, v___x_226_);
v___x_232_ = lean_apply_4(v_miss_195_, v___x_224_, lean_box(0), v___x_231_, lean_box(0));
return v___x_232_;
}
}
v___jp_239_:
{
uint8_t v___x_246_; 
v___x_246_ = lean_uint32_dec_eq(v___y_245_, v___y_242_);
if (v___x_246_ == 0)
{
uint32_t v___x_247_; uint32_t v_o3_248_; 
v___x_247_ = lean_uint32_mod(v___y_245_, v___y_244_);
v_o3_248_ = lean_uint32_add(v___y_241_, v___x_247_);
if (lean_obj_tag(v_alpha_238_) == 0)
{
lean_object* v_alpha_249_; 
v_alpha_249_ = lean_ctor_get(v_codes_234_, 3);
if (lean_obj_tag(v_alpha_249_) == 0)
{
lean_object* v_s_250_; lean_object* v___x_251_; uint8_t v___x_252_; 
v_s_250_ = lean_ctor_get(v_alpha_249_, 0);
v___x_251_ = lean_unsigned_to_nat(268435456u);
v___x_252_ = lean_nat_dec_lt(v_s_250_, v___x_251_);
if (v___x_252_ == 0)
{
v___y_198_ = v___y_245_;
v___y_199_ = v_o3_248_;
v___y_200_ = v___y_240_;
v___y_201_ = v___y_242_;
v___y_202_ = v___y_243_;
v___y_203_ = v___y_244_;
v___y_204_ = v___y_242_;
goto v___jp_197_;
}
else
{
uint32_t v___x_253_; uint32_t v___x_254_; uint32_t v___x_255_; 
v___x_253_ = lean_uint32_of_nat(v_s_250_);
v___x_254_ = 4;
v___x_255_ = lean_uint32_shift_left(v___x_253_, v___x_254_);
v___y_198_ = v___y_245_;
v___y_199_ = v_o3_248_;
v___y_200_ = v___y_240_;
v___y_201_ = v___y_242_;
v___y_202_ = v___y_243_;
v___y_203_ = v___y_244_;
v___y_204_ = v___x_255_;
goto v___jp_197_;
}
}
else
{
v___y_198_ = v___y_245_;
v___y_199_ = v_o3_248_;
v___y_200_ = v___y_240_;
v___y_201_ = v___y_242_;
v___y_202_ = v___y_243_;
v___y_203_ = v___y_244_;
v___y_204_ = v___y_242_;
goto v___jp_197_;
}
}
else
{
lean_object* v_val_256_; uint32_t v___x_257_; uint64_t v___x_258_; uint64_t v___x_259_; uint8_t v___x_260_; size_t v___x_261_; size_t v___x_262_; size_t v_i_263_; uint8_t v_a_264_; size_t v___x_265_; uint8_t v_b_266_; uint32_t v___x_267_; uint32_t v___x_268_; uint32_t v___x_269_; uint32_t v___x_270_; uint32_t v_packed_271_; uint32_t v___x_272_; uint8_t v___x_273_; 
v_val_256_ = lean_ctor_get(v_alpha_238_, 0);
v___x_257_ = lean_uint32_add(v_al_193_, v_o3_248_);
v___x_258_ = lean_uint32_to_uint64(v___x_257_);
v___x_259_ = lean_uint64_shift_right(v_word_192_, v___x_258_);
v___x_260_ = lean_uint64_to_uint8(v___x_259_);
v___x_261_ = lean_uint8_to_usize(v___x_260_);
v___x_262_ = ((size_t)1ULL);
v_i_263_ = lean_usize_shift_left(v___x_261_, v___x_262_);
v_a_264_ = lean_byte_array_uget(v_val_256_, v_i_263_);
v___x_265_ = lean_usize_add(v_i_263_, v___x_262_);
v_b_266_ = lean_byte_array_uget(v_val_256_, v___x_265_);
v___x_267_ = lean_uint8_to_uint32(v_a_264_);
v___x_268_ = lean_uint8_to_uint32(v_b_266_);
v___x_269_ = 8;
v___x_270_ = lean_uint32_shift_left(v___x_268_, v___x_269_);
v_packed_271_ = lean_uint32_add(v___x_267_, v___x_270_);
v___x_272_ = 0;
v___x_273_ = lean_uint32_dec_eq(v_packed_271_, v___x_272_);
if (v___x_273_ == 0)
{
v___y_198_ = v___y_245_;
v___y_199_ = v_o3_248_;
v___y_200_ = v___y_240_;
v___y_201_ = v___y_242_;
v___y_202_ = v___y_243_;
v___y_203_ = v___y_244_;
v___y_204_ = v_packed_271_;
goto v___jp_197_;
}
else
{
v___y_198_ = v___y_245_;
v___y_199_ = v_o3_248_;
v___y_200_ = v___y_240_;
v___y_201_ = v___y_242_;
v___y_202_ = v___y_243_;
v___y_203_ = v___y_244_;
v___y_204_ = v___y_242_;
goto v___jp_197_;
}
}
}
else
{
lean_object* v___x_274_; uint32_t v___x_275_; uint32_t v___x_276_; uint32_t v___x_277_; lean_object* v___x_278_; lean_object* v___x_279_; lean_object* v___x_280_; 
lean_dec(v_hit_196_);
v___x_274_ = lean_uint32_to_nat(v___y_241_);
v___x_275_ = 4;
v___x_276_ = lean_uint32_shift_right(v___y_243_, v___x_275_);
v___x_277_ = lean_uint32_shift_right(v___y_240_, v___x_275_);
v___x_278_ = lean_uint32_to_nat(v___x_277_);
v___x_279_ = lean_alloc_ctor(2, 1, 4);
lean_ctor_set(v___x_279_, 0, v___x_278_);
lean_ctor_set_uint32(v___x_279_, sizeof(void*)*1, v___x_276_);
v___x_280_ = lean_apply_4(v_miss_195_, v___x_274_, lean_box(0), v___x_279_, lean_box(0));
return v___x_280_;
}
}
v___jp_281_:
{
uint8_t v___x_287_; 
v___x_287_ = lean_uint32_dec_eq(v___y_286_, v___y_283_);
if (v___x_287_ == 0)
{
uint32_t v___x_288_; uint32_t v_o2_289_; 
v___x_288_ = lean_uint32_mod(v___y_286_, v___y_285_);
v_o2_289_ = lean_uint32_add(v___y_282_, v___x_288_);
if (lean_obj_tag(v_blue_237_) == 0)
{
lean_object* v_blue_290_; 
v_blue_290_ = lean_ctor_get(v_codes_234_, 2);
if (lean_obj_tag(v_blue_290_) == 0)
{
lean_object* v_s_291_; lean_object* v___x_292_; uint8_t v___x_293_; 
v_s_291_ = lean_ctor_get(v_blue_290_, 0);
v___x_292_ = lean_unsigned_to_nat(268435456u);
v___x_293_ = lean_nat_dec_lt(v_s_291_, v___x_292_);
if (v___x_293_ == 0)
{
v___y_240_ = v___y_286_;
v___y_241_ = v_o2_289_;
v___y_242_ = v___y_283_;
v___y_243_ = v___y_284_;
v___y_244_ = v___y_285_;
v___y_245_ = v___y_283_;
goto v___jp_239_;
}
else
{
uint32_t v___x_294_; uint32_t v___x_295_; uint32_t v___x_296_; 
v___x_294_ = lean_uint32_of_nat(v_s_291_);
v___x_295_ = 4;
v___x_296_ = lean_uint32_shift_left(v___x_294_, v___x_295_);
v___y_240_ = v___y_286_;
v___y_241_ = v_o2_289_;
v___y_242_ = v___y_283_;
v___y_243_ = v___y_284_;
v___y_244_ = v___y_285_;
v___y_245_ = v___x_296_;
goto v___jp_239_;
}
}
else
{
v___y_240_ = v___y_286_;
v___y_241_ = v_o2_289_;
v___y_242_ = v___y_283_;
v___y_243_ = v___y_284_;
v___y_244_ = v___y_285_;
v___y_245_ = v___y_283_;
goto v___jp_239_;
}
}
else
{
lean_object* v_val_297_; uint32_t v___x_298_; uint64_t v___x_299_; uint64_t v___x_300_; uint8_t v___x_301_; size_t v___x_302_; size_t v___x_303_; size_t v_i_304_; uint8_t v_a_305_; size_t v___x_306_; uint8_t v_b_307_; uint32_t v___x_308_; uint32_t v___x_309_; uint32_t v___x_310_; uint32_t v___x_311_; uint32_t v_packed_312_; uint32_t v___x_313_; uint8_t v___x_314_; 
v_val_297_ = lean_ctor_get(v_blue_237_, 0);
v___x_298_ = lean_uint32_add(v_al_193_, v_o2_289_);
v___x_299_ = lean_uint32_to_uint64(v___x_298_);
v___x_300_ = lean_uint64_shift_right(v_word_192_, v___x_299_);
v___x_301_ = lean_uint64_to_uint8(v___x_300_);
v___x_302_ = lean_uint8_to_usize(v___x_301_);
v___x_303_ = ((size_t)1ULL);
v_i_304_ = lean_usize_shift_left(v___x_302_, v___x_303_);
v_a_305_ = lean_byte_array_uget(v_val_297_, v_i_304_);
v___x_306_ = lean_usize_add(v_i_304_, v___x_303_);
v_b_307_ = lean_byte_array_uget(v_val_297_, v___x_306_);
v___x_308_ = lean_uint8_to_uint32(v_a_305_);
v___x_309_ = lean_uint8_to_uint32(v_b_307_);
v___x_310_ = 8;
v___x_311_ = lean_uint32_shift_left(v___x_309_, v___x_310_);
v_packed_312_ = lean_uint32_add(v___x_308_, v___x_311_);
v___x_313_ = 0;
v___x_314_ = lean_uint32_dec_eq(v_packed_312_, v___x_313_);
if (v___x_314_ == 0)
{
v___y_240_ = v___y_286_;
v___y_241_ = v_o2_289_;
v___y_242_ = v___y_283_;
v___y_243_ = v___y_284_;
v___y_244_ = v___y_285_;
v___y_245_ = v_packed_312_;
goto v___jp_239_;
}
else
{
v___y_240_ = v___y_286_;
v___y_241_ = v_o2_289_;
v___y_242_ = v___y_283_;
v___y_243_ = v___y_284_;
v___y_244_ = v___y_285_;
v___y_245_ = v___y_283_;
goto v___jp_239_;
}
}
}
else
{
lean_object* v___x_315_; uint32_t v___x_316_; uint32_t v___x_317_; lean_object* v___x_318_; lean_object* v___x_319_; 
lean_dec(v_hit_196_);
v___x_315_ = lean_uint32_to_nat(v___y_282_);
v___x_316_ = 4;
v___x_317_ = lean_uint32_shift_right(v___y_284_, v___x_316_);
v___x_318_ = lean_alloc_ctor(1, 0, 4);
lean_ctor_set_uint32(v___x_318_, 0, v___x_317_);
v___x_319_ = lean_apply_4(v_miss_195_, v___x_315_, lean_box(0), v___x_318_, lean_box(0));
return v___x_319_;
}
}
v___jp_320_:
{
uint32_t v___x_322_; uint8_t v___x_323_; 
v___x_322_ = 65535;
v___x_323_ = lean_uint32_dec_eq(v___y_321_, v___x_322_);
if (v___x_323_ == 0)
{
uint32_t v___x_324_; uint32_t v___x_325_; uint32_t v_o1_326_; uint32_t v___x_327_; uint8_t v___x_328_; 
v___x_324_ = 16;
v___x_325_ = lean_uint32_mod(v___y_321_, v___x_324_);
v_o1_326_ = lean_uint32_add(v_off_194_, v___x_325_);
v___x_327_ = 4096;
v___x_328_ = lean_uint32_dec_lt(v___y_321_, v___x_327_);
if (v___x_328_ == 0)
{
uint32_t v___x_329_; uint32_t v_sym_330_; uint32_t v___x_331_; uint8_t v___x_332_; 
v___x_329_ = 4;
v_sym_330_ = lean_uint32_shift_right(v___y_321_, v___x_329_);
v___x_331_ = 280;
v___x_332_ = lean_uint32_dec_le(v___x_331_, v_sym_330_);
if (v___x_332_ == 0)
{
lean_object* v___x_333_; lean_object* v___x_334_; lean_object* v___x_335_; lean_object* v___x_336_; lean_object* v___x_337_; lean_object* v___x_338_; 
lean_dec(v_hit_196_);
v___x_333_ = lean_uint32_to_nat(v_o1_326_);
v___x_334_ = lean_uint32_to_nat(v_sym_330_);
v___x_335_ = lean_unsigned_to_nat(256u);
v___x_336_ = lean_nat_sub(v___x_334_, v___x_335_);
lean_dec(v___x_334_);
v___x_337_ = lean_alloc_ctor(4, 1, 0);
lean_ctor_set(v___x_337_, 0, v___x_336_);
v___x_338_ = lean_apply_4(v_miss_195_, v___x_333_, lean_box(0), v___x_337_, lean_box(0));
return v___x_338_;
}
else
{
uint32_t v___x_339_; lean_object* v_key_340_; uint32_t v___x_341_; lean_object* v___x_342_; lean_object* v___x_343_; lean_object* v___x_344_; 
lean_dec(v_miss_195_);
v___x_339_ = lean_uint32_sub(v_sym_330_, v___x_331_);
v_key_340_ = lean_uint32_to_nat(v___x_339_);
v___x_341_ = lp_lean_x2dwebp_LeanWebP_ColorCache_lookup___redArg(v_cache_191_, v_key_340_);
lean_dec(v_key_340_);
v___x_342_ = lean_box_uint32(v___x_341_);
v___x_343_ = lean_box_uint32(v_o1_326_);
v___x_344_ = lean_apply_4(v_hit_196_, v___x_342_, v___x_343_, lean_box(0), lean_box(0));
return v___x_344_;
}
}
else
{
if (lean_obj_tag(v_red_236_) == 0)
{
lean_object* v_red_345_; 
v_red_345_ = lean_ctor_get(v_codes_234_, 1);
if (lean_obj_tag(v_red_345_) == 0)
{
lean_object* v_s_346_; lean_object* v___x_347_; uint8_t v___x_348_; 
v_s_346_ = lean_ctor_get(v_red_345_, 0);
v___x_347_ = lean_unsigned_to_nat(268435456u);
v___x_348_ = lean_nat_dec_lt(v_s_346_, v___x_347_);
if (v___x_348_ == 0)
{
v___y_282_ = v_o1_326_;
v___y_283_ = v___x_322_;
v___y_284_ = v___y_321_;
v___y_285_ = v___x_324_;
v___y_286_ = v___x_322_;
goto v___jp_281_;
}
else
{
uint32_t v___x_349_; uint32_t v___x_350_; uint32_t v___x_351_; 
v___x_349_ = lean_uint32_of_nat(v_s_346_);
v___x_350_ = 4;
v___x_351_ = lean_uint32_shift_left(v___x_349_, v___x_350_);
v___y_282_ = v_o1_326_;
v___y_283_ = v___x_322_;
v___y_284_ = v___y_321_;
v___y_285_ = v___x_324_;
v___y_286_ = v___x_351_;
goto v___jp_281_;
}
}
else
{
v___y_282_ = v_o1_326_;
v___y_283_ = v___x_322_;
v___y_284_ = v___y_321_;
v___y_285_ = v___x_324_;
v___y_286_ = v___x_322_;
goto v___jp_281_;
}
}
else
{
lean_object* v_val_352_; uint32_t v___x_353_; uint64_t v___x_354_; uint64_t v___x_355_; uint8_t v___x_356_; size_t v___x_357_; size_t v___x_358_; size_t v_i_359_; uint8_t v_a_360_; size_t v___x_361_; uint8_t v_b_362_; uint32_t v___x_363_; uint32_t v___x_364_; uint32_t v___x_365_; uint32_t v___x_366_; uint32_t v_packed_367_; uint32_t v___x_368_; uint8_t v___x_369_; 
v_val_352_ = lean_ctor_get(v_red_236_, 0);
v___x_353_ = lean_uint32_add(v_al_193_, v_o1_326_);
v___x_354_ = lean_uint32_to_uint64(v___x_353_);
v___x_355_ = lean_uint64_shift_right(v_word_192_, v___x_354_);
v___x_356_ = lean_uint64_to_uint8(v___x_355_);
v___x_357_ = lean_uint8_to_usize(v___x_356_);
v___x_358_ = ((size_t)1ULL);
v_i_359_ = lean_usize_shift_left(v___x_357_, v___x_358_);
v_a_360_ = lean_byte_array_uget(v_val_352_, v_i_359_);
v___x_361_ = lean_usize_add(v_i_359_, v___x_358_);
v_b_362_ = lean_byte_array_uget(v_val_352_, v___x_361_);
v___x_363_ = lean_uint8_to_uint32(v_a_360_);
v___x_364_ = lean_uint8_to_uint32(v_b_362_);
v___x_365_ = 8;
v___x_366_ = lean_uint32_shift_left(v___x_364_, v___x_365_);
v_packed_367_ = lean_uint32_add(v___x_363_, v___x_366_);
v___x_368_ = 0;
v___x_369_ = lean_uint32_dec_eq(v_packed_367_, v___x_368_);
if (v___x_369_ == 0)
{
v___y_282_ = v_o1_326_;
v___y_283_ = v___x_322_;
v___y_284_ = v___y_321_;
v___y_285_ = v___x_324_;
v___y_286_ = v_packed_367_;
goto v___jp_281_;
}
else
{
v___y_282_ = v_o1_326_;
v___y_283_ = v___x_322_;
v___y_284_ = v___y_321_;
v___y_285_ = v___x_324_;
v___y_286_ = v___x_322_;
goto v___jp_281_;
}
}
}
}
else
{
lean_object* v___x_370_; lean_object* v___x_371_; lean_object* v___x_372_; 
lean_dec(v_hit_196_);
v___x_370_ = lean_uint32_to_nat(v_off_194_);
v___x_371_ = lean_box(0);
v___x_372_ = lean_apply_4(v_miss_195_, v___x_370_, lean_box(0), v___x_371_, lean_box(0));
return v___x_372_;
}
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withToken___redArg___boxed(lean_object* v_g_401_, lean_object* v_cache_402_, lean_object* v_word_403_, lean_object* v_al_404_, lean_object* v_off_405_, lean_object* v_miss_406_, lean_object* v_hit_407_){
_start:
{
uint64_t v_word_boxed_408_; uint32_t v_al_boxed_409_; uint32_t v_off_boxed_410_; lean_object* v_res_411_; 
v_word_boxed_408_ = lean_unbox_uint64(v_word_403_);
lean_dec_ref(v_word_403_);
v_al_boxed_409_ = lean_unbox_uint32(v_al_404_);
lean_dec(v_al_404_);
v_off_boxed_410_ = lean_unbox_uint32(v_off_405_);
lean_dec(v_off_405_);
v_res_411_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withToken___redArg(v_g_401_, v_cache_402_, v_word_boxed_408_, v_al_boxed_409_, v_off_boxed_410_, v_miss_406_, v_hit_407_);
lean_dec_ref(v_cache_402_);
lean_dec_ref(v_g_401_);
return v_res_411_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withToken(lean_object* v_b_412_, lean_object* v_cs_413_, lean_object* v_00_u03b1_414_, lean_object* v_g_415_, lean_object* v_cache_416_, lean_object* v_base_417_, lean_object* v_room_418_, uint64_t v_word_419_, lean_object* v_hw_420_, uint32_t v_al_421_, lean_object* v_hal_422_, uint32_t v_off_423_, lean_object* v_hoff_424_, lean_object* v_miss_425_, lean_object* v_hit_426_){
_start:
{
uint32_t v___y_428_; uint32_t v___y_429_; uint32_t v___y_430_; uint32_t v___y_431_; uint32_t v___y_432_; uint32_t v___y_433_; uint32_t v___y_434_; lean_object* v_tables_463_; lean_object* v_codes_464_; lean_object* v_green_465_; lean_object* v_red_466_; lean_object* v_blue_467_; lean_object* v_alpha_468_; uint32_t v___y_470_; uint32_t v___y_471_; uint32_t v___y_472_; uint32_t v___y_473_; uint32_t v___y_474_; uint32_t v___y_475_; uint32_t v___y_512_; uint32_t v___y_513_; uint32_t v___y_514_; uint32_t v___y_515_; uint32_t v___y_516_; uint32_t v___y_551_; 
v_tables_463_ = lean_ctor_get(v_g_415_, 1);
v_codes_464_ = lean_ctor_get(v_g_415_, 0);
v_green_465_ = lean_ctor_get(v_tables_463_, 0);
v_red_466_ = lean_ctor_get(v_tables_463_, 1);
v_blue_467_ = lean_ctor_get(v_tables_463_, 2);
v_alpha_468_ = lean_ctor_get(v_tables_463_, 3);
if (lean_obj_tag(v_green_465_) == 0)
{
lean_object* v_green_603_; 
v_green_603_ = lean_ctor_get(v_codes_464_, 0);
if (lean_obj_tag(v_green_603_) == 0)
{
lean_object* v_s_604_; lean_object* v___x_605_; uint8_t v___x_606_; 
v_s_604_ = lean_ctor_get(v_green_603_, 0);
v___x_605_ = lean_unsigned_to_nat(268435456u);
v___x_606_ = lean_nat_dec_lt(v_s_604_, v___x_605_);
if (v___x_606_ == 0)
{
uint32_t v___x_607_; 
v___x_607_ = 65535;
v___y_551_ = v___x_607_;
goto v___jp_550_;
}
else
{
uint32_t v___x_608_; uint32_t v___x_609_; uint32_t v___x_610_; 
v___x_608_ = lean_uint32_of_nat(v_s_604_);
v___x_609_ = 4;
v___x_610_ = lean_uint32_shift_left(v___x_608_, v___x_609_);
v___y_551_ = v___x_610_;
goto v___jp_550_;
}
}
else
{
uint32_t v___x_611_; 
v___x_611_ = 65535;
v___y_551_ = v___x_611_;
goto v___jp_550_;
}
}
else
{
lean_object* v_val_612_; uint32_t v___x_613_; uint64_t v___x_614_; uint64_t v___x_615_; uint8_t v___x_616_; size_t v___x_617_; size_t v___x_618_; size_t v_i_619_; uint8_t v_a_620_; size_t v___x_621_; uint8_t v_b_622_; uint32_t v___x_623_; uint32_t v___x_624_; uint32_t v___x_625_; uint32_t v___x_626_; uint32_t v_packed_627_; uint32_t v___x_628_; uint8_t v___x_629_; 
v_val_612_ = lean_ctor_get(v_green_465_, 0);
v___x_613_ = lean_uint32_add(v_al_421_, v_off_423_);
v___x_614_ = lean_uint32_to_uint64(v___x_613_);
v___x_615_ = lean_uint64_shift_right(v_word_419_, v___x_614_);
v___x_616_ = lean_uint64_to_uint8(v___x_615_);
v___x_617_ = lean_uint8_to_usize(v___x_616_);
v___x_618_ = ((size_t)1ULL);
v_i_619_ = lean_usize_shift_left(v___x_617_, v___x_618_);
v_a_620_ = lean_byte_array_uget(v_val_612_, v_i_619_);
v___x_621_ = lean_usize_add(v_i_619_, v___x_618_);
v_b_622_ = lean_byte_array_uget(v_val_612_, v___x_621_);
v___x_623_ = lean_uint8_to_uint32(v_a_620_);
v___x_624_ = lean_uint8_to_uint32(v_b_622_);
v___x_625_ = 8;
v___x_626_ = lean_uint32_shift_left(v___x_624_, v___x_625_);
v_packed_627_ = lean_uint32_add(v___x_623_, v___x_626_);
v___x_628_ = 0;
v___x_629_ = lean_uint32_dec_eq(v_packed_627_, v___x_628_);
if (v___x_629_ == 0)
{
v___y_551_ = v_packed_627_;
goto v___jp_550_;
}
else
{
uint32_t v___x_630_; 
v___x_630_ = 65535;
v___y_551_ = v___x_630_;
goto v___jp_550_;
}
}
v___jp_427_:
{
uint8_t v___x_435_; 
v___x_435_ = lean_uint32_dec_eq(v___y_434_, v___y_431_);
if (v___x_435_ == 0)
{
uint32_t v___x_436_; uint32_t v_o4_437_; uint32_t v___x_438_; uint32_t v___x_439_; uint32_t v___x_440_; uint32_t v___x_441_; uint32_t v___x_442_; uint32_t v___x_443_; uint32_t v___x_444_; uint32_t v___x_445_; uint32_t v___x_446_; uint32_t v___x_447_; uint32_t v___x_448_; uint32_t v___x_449_; uint32_t v_px_450_; lean_object* v___x_451_; lean_object* v___x_452_; lean_object* v___x_453_; 
lean_dec(v_miss_425_);
v___x_436_ = lean_uint32_mod(v___y_434_, v___y_433_);
v_o4_437_ = lean_uint32_add(v___y_429_, v___x_436_);
v___x_438_ = 4;
v___x_439_ = lean_uint32_shift_right(v___y_434_, v___x_438_);
v___x_440_ = 24;
v___x_441_ = lean_uint32_shift_left(v___x_439_, v___x_440_);
v___x_442_ = lean_uint32_shift_right(v___y_430_, v___x_438_);
v___x_443_ = lean_uint32_shift_left(v___x_442_, v___y_433_);
v___x_444_ = lean_uint32_lor(v___x_441_, v___x_443_);
v___x_445_ = lean_uint32_shift_right(v___y_432_, v___x_438_);
v___x_446_ = 8;
v___x_447_ = lean_uint32_shift_left(v___x_445_, v___x_446_);
v___x_448_ = lean_uint32_lor(v___x_444_, v___x_447_);
v___x_449_ = lean_uint32_shift_right(v___y_428_, v___x_438_);
v_px_450_ = lean_uint32_lor(v___x_448_, v___x_449_);
v___x_451_ = lean_box_uint32(v_px_450_);
v___x_452_ = lean_box_uint32(v_o4_437_);
v___x_453_ = lean_apply_4(v_hit_426_, v___x_451_, v___x_452_, lean_box(0), lean_box(0));
return v___x_453_;
}
else
{
lean_object* v___x_454_; uint32_t v___x_455_; uint32_t v___x_456_; uint32_t v___x_457_; lean_object* v___x_458_; uint32_t v___x_459_; lean_object* v___x_460_; lean_object* v___x_461_; lean_object* v___x_462_; 
lean_dec(v_hit_426_);
v___x_454_ = lean_uint32_to_nat(v___y_429_);
v___x_455_ = 4;
v___x_456_ = lean_uint32_shift_right(v___y_432_, v___x_455_);
v___x_457_ = lean_uint32_shift_right(v___y_430_, v___x_455_);
v___x_458_ = lean_uint32_to_nat(v___x_457_);
v___x_459_ = lean_uint32_shift_right(v___y_428_, v___x_455_);
v___x_460_ = lean_uint32_to_nat(v___x_459_);
v___x_461_ = lean_alloc_ctor(3, 2, 4);
lean_ctor_set(v___x_461_, 0, v___x_458_);
lean_ctor_set(v___x_461_, 1, v___x_460_);
lean_ctor_set_uint32(v___x_461_, sizeof(void*)*2, v___x_456_);
v___x_462_ = lean_apply_4(v_miss_425_, v___x_454_, lean_box(0), v___x_461_, lean_box(0));
return v___x_462_;
}
}
v___jp_469_:
{
uint8_t v___x_476_; 
v___x_476_ = lean_uint32_dec_eq(v___y_475_, v___y_472_);
if (v___x_476_ == 0)
{
uint32_t v___x_477_; uint32_t v_o3_478_; 
v___x_477_ = lean_uint32_mod(v___y_475_, v___y_474_);
v_o3_478_ = lean_uint32_add(v___y_471_, v___x_477_);
if (lean_obj_tag(v_alpha_468_) == 0)
{
lean_object* v_alpha_479_; 
v_alpha_479_ = lean_ctor_get(v_codes_464_, 3);
if (lean_obj_tag(v_alpha_479_) == 0)
{
lean_object* v_s_480_; lean_object* v___x_481_; uint8_t v___x_482_; 
v_s_480_ = lean_ctor_get(v_alpha_479_, 0);
v___x_481_ = lean_unsigned_to_nat(268435456u);
v___x_482_ = lean_nat_dec_lt(v_s_480_, v___x_481_);
if (v___x_482_ == 0)
{
v___y_428_ = v___y_475_;
v___y_429_ = v_o3_478_;
v___y_430_ = v___y_470_;
v___y_431_ = v___y_472_;
v___y_432_ = v___y_473_;
v___y_433_ = v___y_474_;
v___y_434_ = v___y_472_;
goto v___jp_427_;
}
else
{
uint32_t v___x_483_; uint32_t v___x_484_; uint32_t v___x_485_; 
v___x_483_ = lean_uint32_of_nat(v_s_480_);
v___x_484_ = 4;
v___x_485_ = lean_uint32_shift_left(v___x_483_, v___x_484_);
v___y_428_ = v___y_475_;
v___y_429_ = v_o3_478_;
v___y_430_ = v___y_470_;
v___y_431_ = v___y_472_;
v___y_432_ = v___y_473_;
v___y_433_ = v___y_474_;
v___y_434_ = v___x_485_;
goto v___jp_427_;
}
}
else
{
v___y_428_ = v___y_475_;
v___y_429_ = v_o3_478_;
v___y_430_ = v___y_470_;
v___y_431_ = v___y_472_;
v___y_432_ = v___y_473_;
v___y_433_ = v___y_474_;
v___y_434_ = v___y_472_;
goto v___jp_427_;
}
}
else
{
lean_object* v_val_486_; uint32_t v___x_487_; uint64_t v___x_488_; uint64_t v___x_489_; uint8_t v___x_490_; size_t v___x_491_; size_t v___x_492_; size_t v_i_493_; uint8_t v_a_494_; size_t v___x_495_; uint8_t v_b_496_; uint32_t v___x_497_; uint32_t v___x_498_; uint32_t v___x_499_; uint32_t v___x_500_; uint32_t v_packed_501_; uint32_t v___x_502_; uint8_t v___x_503_; 
v_val_486_ = lean_ctor_get(v_alpha_468_, 0);
v___x_487_ = lean_uint32_add(v_al_421_, v_o3_478_);
v___x_488_ = lean_uint32_to_uint64(v___x_487_);
v___x_489_ = lean_uint64_shift_right(v_word_419_, v___x_488_);
v___x_490_ = lean_uint64_to_uint8(v___x_489_);
v___x_491_ = lean_uint8_to_usize(v___x_490_);
v___x_492_ = ((size_t)1ULL);
v_i_493_ = lean_usize_shift_left(v___x_491_, v___x_492_);
v_a_494_ = lean_byte_array_uget(v_val_486_, v_i_493_);
v___x_495_ = lean_usize_add(v_i_493_, v___x_492_);
v_b_496_ = lean_byte_array_uget(v_val_486_, v___x_495_);
v___x_497_ = lean_uint8_to_uint32(v_a_494_);
v___x_498_ = lean_uint8_to_uint32(v_b_496_);
v___x_499_ = 8;
v___x_500_ = lean_uint32_shift_left(v___x_498_, v___x_499_);
v_packed_501_ = lean_uint32_add(v___x_497_, v___x_500_);
v___x_502_ = 0;
v___x_503_ = lean_uint32_dec_eq(v_packed_501_, v___x_502_);
if (v___x_503_ == 0)
{
v___y_428_ = v___y_475_;
v___y_429_ = v_o3_478_;
v___y_430_ = v___y_470_;
v___y_431_ = v___y_472_;
v___y_432_ = v___y_473_;
v___y_433_ = v___y_474_;
v___y_434_ = v_packed_501_;
goto v___jp_427_;
}
else
{
v___y_428_ = v___y_475_;
v___y_429_ = v_o3_478_;
v___y_430_ = v___y_470_;
v___y_431_ = v___y_472_;
v___y_432_ = v___y_473_;
v___y_433_ = v___y_474_;
v___y_434_ = v___y_472_;
goto v___jp_427_;
}
}
}
else
{
lean_object* v___x_504_; uint32_t v___x_505_; uint32_t v___x_506_; uint32_t v___x_507_; lean_object* v___x_508_; lean_object* v___x_509_; lean_object* v___x_510_; 
lean_dec(v_hit_426_);
v___x_504_ = lean_uint32_to_nat(v___y_471_);
v___x_505_ = 4;
v___x_506_ = lean_uint32_shift_right(v___y_473_, v___x_505_);
v___x_507_ = lean_uint32_shift_right(v___y_470_, v___x_505_);
v___x_508_ = lean_uint32_to_nat(v___x_507_);
v___x_509_ = lean_alloc_ctor(2, 1, 4);
lean_ctor_set(v___x_509_, 0, v___x_508_);
lean_ctor_set_uint32(v___x_509_, sizeof(void*)*1, v___x_506_);
v___x_510_ = lean_apply_4(v_miss_425_, v___x_504_, lean_box(0), v___x_509_, lean_box(0));
return v___x_510_;
}
}
v___jp_511_:
{
uint8_t v___x_517_; 
v___x_517_ = lean_uint32_dec_eq(v___y_516_, v___y_513_);
if (v___x_517_ == 0)
{
uint32_t v___x_518_; uint32_t v_o2_519_; 
v___x_518_ = lean_uint32_mod(v___y_516_, v___y_515_);
v_o2_519_ = lean_uint32_add(v___y_512_, v___x_518_);
if (lean_obj_tag(v_blue_467_) == 0)
{
lean_object* v_blue_520_; 
v_blue_520_ = lean_ctor_get(v_codes_464_, 2);
if (lean_obj_tag(v_blue_520_) == 0)
{
lean_object* v_s_521_; lean_object* v___x_522_; uint8_t v___x_523_; 
v_s_521_ = lean_ctor_get(v_blue_520_, 0);
v___x_522_ = lean_unsigned_to_nat(268435456u);
v___x_523_ = lean_nat_dec_lt(v_s_521_, v___x_522_);
if (v___x_523_ == 0)
{
v___y_470_ = v___y_516_;
v___y_471_ = v_o2_519_;
v___y_472_ = v___y_513_;
v___y_473_ = v___y_514_;
v___y_474_ = v___y_515_;
v___y_475_ = v___y_513_;
goto v___jp_469_;
}
else
{
uint32_t v___x_524_; uint32_t v___x_525_; uint32_t v___x_526_; 
v___x_524_ = lean_uint32_of_nat(v_s_521_);
v___x_525_ = 4;
v___x_526_ = lean_uint32_shift_left(v___x_524_, v___x_525_);
v___y_470_ = v___y_516_;
v___y_471_ = v_o2_519_;
v___y_472_ = v___y_513_;
v___y_473_ = v___y_514_;
v___y_474_ = v___y_515_;
v___y_475_ = v___x_526_;
goto v___jp_469_;
}
}
else
{
v___y_470_ = v___y_516_;
v___y_471_ = v_o2_519_;
v___y_472_ = v___y_513_;
v___y_473_ = v___y_514_;
v___y_474_ = v___y_515_;
v___y_475_ = v___y_513_;
goto v___jp_469_;
}
}
else
{
lean_object* v_val_527_; uint32_t v___x_528_; uint64_t v___x_529_; uint64_t v___x_530_; uint8_t v___x_531_; size_t v___x_532_; size_t v___x_533_; size_t v_i_534_; uint8_t v_a_535_; size_t v___x_536_; uint8_t v_b_537_; uint32_t v___x_538_; uint32_t v___x_539_; uint32_t v___x_540_; uint32_t v___x_541_; uint32_t v_packed_542_; uint32_t v___x_543_; uint8_t v___x_544_; 
v_val_527_ = lean_ctor_get(v_blue_467_, 0);
v___x_528_ = lean_uint32_add(v_al_421_, v_o2_519_);
v___x_529_ = lean_uint32_to_uint64(v___x_528_);
v___x_530_ = lean_uint64_shift_right(v_word_419_, v___x_529_);
v___x_531_ = lean_uint64_to_uint8(v___x_530_);
v___x_532_ = lean_uint8_to_usize(v___x_531_);
v___x_533_ = ((size_t)1ULL);
v_i_534_ = lean_usize_shift_left(v___x_532_, v___x_533_);
v_a_535_ = lean_byte_array_uget(v_val_527_, v_i_534_);
v___x_536_ = lean_usize_add(v_i_534_, v___x_533_);
v_b_537_ = lean_byte_array_uget(v_val_527_, v___x_536_);
v___x_538_ = lean_uint8_to_uint32(v_a_535_);
v___x_539_ = lean_uint8_to_uint32(v_b_537_);
v___x_540_ = 8;
v___x_541_ = lean_uint32_shift_left(v___x_539_, v___x_540_);
v_packed_542_ = lean_uint32_add(v___x_538_, v___x_541_);
v___x_543_ = 0;
v___x_544_ = lean_uint32_dec_eq(v_packed_542_, v___x_543_);
if (v___x_544_ == 0)
{
v___y_470_ = v___y_516_;
v___y_471_ = v_o2_519_;
v___y_472_ = v___y_513_;
v___y_473_ = v___y_514_;
v___y_474_ = v___y_515_;
v___y_475_ = v_packed_542_;
goto v___jp_469_;
}
else
{
v___y_470_ = v___y_516_;
v___y_471_ = v_o2_519_;
v___y_472_ = v___y_513_;
v___y_473_ = v___y_514_;
v___y_474_ = v___y_515_;
v___y_475_ = v___y_513_;
goto v___jp_469_;
}
}
}
else
{
lean_object* v___x_545_; uint32_t v___x_546_; uint32_t v___x_547_; lean_object* v___x_548_; lean_object* v___x_549_; 
lean_dec(v_hit_426_);
v___x_545_ = lean_uint32_to_nat(v___y_512_);
v___x_546_ = 4;
v___x_547_ = lean_uint32_shift_right(v___y_514_, v___x_546_);
v___x_548_ = lean_alloc_ctor(1, 0, 4);
lean_ctor_set_uint32(v___x_548_, 0, v___x_547_);
v___x_549_ = lean_apply_4(v_miss_425_, v___x_545_, lean_box(0), v___x_548_, lean_box(0));
return v___x_549_;
}
}
v___jp_550_:
{
uint32_t v___x_552_; uint8_t v___x_553_; 
v___x_552_ = 65535;
v___x_553_ = lean_uint32_dec_eq(v___y_551_, v___x_552_);
if (v___x_553_ == 0)
{
uint32_t v___x_554_; uint32_t v___x_555_; uint32_t v_o1_556_; uint32_t v___x_557_; uint8_t v___x_558_; 
v___x_554_ = 16;
v___x_555_ = lean_uint32_mod(v___y_551_, v___x_554_);
v_o1_556_ = lean_uint32_add(v_off_423_, v___x_555_);
v___x_557_ = 4096;
v___x_558_ = lean_uint32_dec_lt(v___y_551_, v___x_557_);
if (v___x_558_ == 0)
{
uint32_t v___x_559_; uint32_t v_sym_560_; uint32_t v___x_561_; uint8_t v___x_562_; 
v___x_559_ = 4;
v_sym_560_ = lean_uint32_shift_right(v___y_551_, v___x_559_);
v___x_561_ = 280;
v___x_562_ = lean_uint32_dec_le(v___x_561_, v_sym_560_);
if (v___x_562_ == 0)
{
lean_object* v___x_563_; lean_object* v___x_564_; lean_object* v___x_565_; lean_object* v___x_566_; lean_object* v___x_567_; lean_object* v___x_568_; 
lean_dec(v_hit_426_);
v___x_563_ = lean_uint32_to_nat(v_o1_556_);
v___x_564_ = lean_uint32_to_nat(v_sym_560_);
v___x_565_ = lean_unsigned_to_nat(256u);
v___x_566_ = lean_nat_sub(v___x_564_, v___x_565_);
lean_dec(v___x_564_);
v___x_567_ = lean_alloc_ctor(4, 1, 0);
lean_ctor_set(v___x_567_, 0, v___x_566_);
v___x_568_ = lean_apply_4(v_miss_425_, v___x_563_, lean_box(0), v___x_567_, lean_box(0));
return v___x_568_;
}
else
{
uint32_t v___x_569_; lean_object* v_key_570_; uint32_t v___x_571_; lean_object* v___x_572_; lean_object* v___x_573_; lean_object* v___x_574_; 
lean_dec(v_miss_425_);
v___x_569_ = lean_uint32_sub(v_sym_560_, v___x_561_);
v_key_570_ = lean_uint32_to_nat(v___x_569_);
v___x_571_ = lp_lean_x2dwebp_LeanWebP_ColorCache_lookup___redArg(v_cache_416_, v_key_570_);
lean_dec(v_key_570_);
v___x_572_ = lean_box_uint32(v___x_571_);
v___x_573_ = lean_box_uint32(v_o1_556_);
v___x_574_ = lean_apply_4(v_hit_426_, v___x_572_, v___x_573_, lean_box(0), lean_box(0));
return v___x_574_;
}
}
else
{
if (lean_obj_tag(v_red_466_) == 0)
{
lean_object* v_red_575_; 
v_red_575_ = lean_ctor_get(v_codes_464_, 1);
if (lean_obj_tag(v_red_575_) == 0)
{
lean_object* v_s_576_; lean_object* v___x_577_; uint8_t v___x_578_; 
v_s_576_ = lean_ctor_get(v_red_575_, 0);
v___x_577_ = lean_unsigned_to_nat(268435456u);
v___x_578_ = lean_nat_dec_lt(v_s_576_, v___x_577_);
if (v___x_578_ == 0)
{
v___y_512_ = v_o1_556_;
v___y_513_ = v___x_552_;
v___y_514_ = v___y_551_;
v___y_515_ = v___x_554_;
v___y_516_ = v___x_552_;
goto v___jp_511_;
}
else
{
uint32_t v___x_579_; uint32_t v___x_580_; uint32_t v___x_581_; 
v___x_579_ = lean_uint32_of_nat(v_s_576_);
v___x_580_ = 4;
v___x_581_ = lean_uint32_shift_left(v___x_579_, v___x_580_);
v___y_512_ = v_o1_556_;
v___y_513_ = v___x_552_;
v___y_514_ = v___y_551_;
v___y_515_ = v___x_554_;
v___y_516_ = v___x_581_;
goto v___jp_511_;
}
}
else
{
v___y_512_ = v_o1_556_;
v___y_513_ = v___x_552_;
v___y_514_ = v___y_551_;
v___y_515_ = v___x_554_;
v___y_516_ = v___x_552_;
goto v___jp_511_;
}
}
else
{
lean_object* v_val_582_; uint32_t v___x_583_; uint64_t v___x_584_; uint64_t v___x_585_; uint8_t v___x_586_; size_t v___x_587_; size_t v___x_588_; size_t v_i_589_; uint8_t v_a_590_; size_t v___x_591_; uint8_t v_b_592_; uint32_t v___x_593_; uint32_t v___x_594_; uint32_t v___x_595_; uint32_t v___x_596_; uint32_t v_packed_597_; uint32_t v___x_598_; uint8_t v___x_599_; 
v_val_582_ = lean_ctor_get(v_red_466_, 0);
v___x_583_ = lean_uint32_add(v_al_421_, v_o1_556_);
v___x_584_ = lean_uint32_to_uint64(v___x_583_);
v___x_585_ = lean_uint64_shift_right(v_word_419_, v___x_584_);
v___x_586_ = lean_uint64_to_uint8(v___x_585_);
v___x_587_ = lean_uint8_to_usize(v___x_586_);
v___x_588_ = ((size_t)1ULL);
v_i_589_ = lean_usize_shift_left(v___x_587_, v___x_588_);
v_a_590_ = lean_byte_array_uget(v_val_582_, v_i_589_);
v___x_591_ = lean_usize_add(v_i_589_, v___x_588_);
v_b_592_ = lean_byte_array_uget(v_val_582_, v___x_591_);
v___x_593_ = lean_uint8_to_uint32(v_a_590_);
v___x_594_ = lean_uint8_to_uint32(v_b_592_);
v___x_595_ = 8;
v___x_596_ = lean_uint32_shift_left(v___x_594_, v___x_595_);
v_packed_597_ = lean_uint32_add(v___x_593_, v___x_596_);
v___x_598_ = 0;
v___x_599_ = lean_uint32_dec_eq(v_packed_597_, v___x_598_);
if (v___x_599_ == 0)
{
v___y_512_ = v_o1_556_;
v___y_513_ = v___x_552_;
v___y_514_ = v___y_551_;
v___y_515_ = v___x_554_;
v___y_516_ = v_packed_597_;
goto v___jp_511_;
}
else
{
v___y_512_ = v_o1_556_;
v___y_513_ = v___x_552_;
v___y_514_ = v___y_551_;
v___y_515_ = v___x_554_;
v___y_516_ = v___x_552_;
goto v___jp_511_;
}
}
}
}
else
{
lean_object* v___x_600_; lean_object* v___x_601_; lean_object* v___x_602_; 
lean_dec(v_hit_426_);
v___x_600_ = lean_uint32_to_nat(v_off_423_);
v___x_601_ = lean_box(0);
v___x_602_ = lean_apply_4(v_miss_425_, v___x_600_, lean_box(0), v___x_601_, lean_box(0));
return v___x_602_;
}
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withToken___boxed(lean_object* v_b_631_, lean_object* v_cs_632_, lean_object* v_00_u03b1_633_, lean_object* v_g_634_, lean_object* v_cache_635_, lean_object* v_base_636_, lean_object* v_room_637_, lean_object* v_word_638_, lean_object* v_hw_639_, lean_object* v_al_640_, lean_object* v_hal_641_, lean_object* v_off_642_, lean_object* v_hoff_643_, lean_object* v_miss_644_, lean_object* v_hit_645_){
_start:
{
uint64_t v_word_boxed_646_; uint32_t v_al_boxed_647_; uint32_t v_off_boxed_648_; lean_object* v_res_649_; 
v_word_boxed_646_ = lean_unbox_uint64(v_word_638_);
lean_dec_ref(v_word_638_);
v_al_boxed_647_ = lean_unbox_uint32(v_al_640_);
lean_dec(v_al_640_);
v_off_boxed_648_ = lean_unbox_uint32(v_off_642_);
lean_dec(v_off_642_);
v_res_649_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withToken(v_b_631_, v_cs_632_, v_00_u03b1_633_, v_g_634_, v_cache_635_, v_base_636_, v_room_637_, v_word_boxed_646_, v_hw_639_, v_al_boxed_647_, v_hal_641_, v_off_boxed_648_, v_hoff_643_, v_miss_644_, v_hit_645_);
lean_dec_ref(v_base_636_);
lean_dec_ref(v_cache_635_);
lean_dec_ref(v_g_634_);
lean_dec(v_cs_632_);
lean_dec_ref(v_b_631_);
return v_res_649_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg(lean_object* v_b_662_, lean_object* v_n_663_, lean_object* v_cs_664_, lean_object* v_read_665_, lean_object* v_first_666_, lean_object* v_width_667_, lean_object* v_group_668_, lean_object* v_cur_669_, lean_object* v_stage_670_, lean_object* v_pixels_671_, lean_object* v_cache_672_, lean_object* v_pos_673_, lean_object* v_next_674_){
_start:
{
uint32_t v_g_676_; lean_object* v_red_677_; lean_object* v_blue_678_; lean_object* v_result_679_; uint32_t v_g_710_; lean_object* v_red_711_; lean_object* v_result_712_; uint32_t v_g_731_; lean_object* v_result_732_; lean_object* v_sym_751_; lean_object* v_r_u2081_752_; 
switch(lean_obj_tag(v_stage_670_))
{
case 0:
{
lean_object* v_codes_789_; lean_object* v_tables_790_; lean_object* v_green_791_; lean_object* v_red_792_; lean_object* v_green_793_; lean_object* v_red_794_; lean_object* v___x_795_; lean_object* v___x_796_; 
lean_dec_ref(v_cur_669_);
v_codes_789_ = lean_ctor_get(v_group_668_, 0);
v_tables_790_ = lean_ctor_get(v_group_668_, 1);
v_green_791_ = lean_ctor_get(v_codes_789_, 0);
v_red_792_ = lean_ctor_get(v_codes_789_, 1);
v_green_793_ = lean_ctor_get(v_tables_790_, 0);
v_red_794_ = lean_ctor_get(v_tables_790_, 1);
v___x_795_ = lp_lean_x2dwebp_LeanWebP_greenAlphabetSize(v_cs_664_);
lean_inc(v_green_793_);
lean_inc_ref(v_green_791_);
v___x_796_ = lean_apply_3(v_first_666_, v___x_795_, v_green_791_, v_green_793_);
if (lean_obj_tag(v___x_796_) == 0)
{
lean_object* v_a_797_; lean_object* v___x_799_; uint8_t v_isShared_800_; uint8_t v_isSharedCheck_804_; 
lean_dec_ref(v_next_674_);
lean_dec(v_pos_673_);
lean_dec_ref(v_cache_672_);
lean_dec_ref(v_pixels_671_);
lean_dec_ref(v_group_668_);
lean_dec_ref(v_read_665_);
v_a_797_ = lean_ctor_get(v___x_796_, 0);
v_isSharedCheck_804_ = !lean_is_exclusive(v___x_796_);
if (v_isSharedCheck_804_ == 0)
{
v___x_799_ = v___x_796_;
v_isShared_800_ = v_isSharedCheck_804_;
goto v_resetjp_798_;
}
else
{
lean_inc(v_a_797_);
lean_dec(v___x_796_);
v___x_799_ = lean_box(0);
v_isShared_800_ = v_isSharedCheck_804_;
goto v_resetjp_798_;
}
v_resetjp_798_:
{
lean_object* v___x_802_; 
if (v_isShared_800_ == 0)
{
v___x_802_ = v___x_799_;
goto v_reusejp_801_;
}
else
{
lean_object* v_reuseFailAlloc_803_; 
v_reuseFailAlloc_803_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_803_, 0, v_a_797_);
v___x_802_ = v_reuseFailAlloc_803_;
goto v_reusejp_801_;
}
v_reusejp_801_:
{
return v___x_802_;
}
}
}
else
{
lean_object* v_a_805_; lean_object* v_fst_806_; lean_object* v_snd_807_; lean_object* v___x_808_; 
v_a_805_ = lean_ctor_get(v___x_796_, 0);
lean_inc(v_a_805_);
lean_dec_ref_known(v___x_796_, 1);
v_fst_806_ = lean_ctor_get(v_a_805_, 0);
lean_inc(v_fst_806_);
v_snd_807_ = lean_ctor_get(v_a_805_, 1);
lean_inc(v_snd_807_);
lean_dec(v_a_805_);
v___x_808_ = lp_lean_x2dwebp_LeanWebP_classifyGreen___redArg(v_fst_806_);
lean_dec(v_fst_806_);
switch(lean_obj_tag(v___x_808_))
{
case 0:
{
uint32_t v_green_809_; lean_object* v___x_810_; lean_object* v___x_811_; 
v_green_809_ = lean_ctor_get_uint32(v___x_808_, 0);
lean_dec_ref_known(v___x_808_, 0);
v___x_810_ = lean_unsigned_to_nat(256u);
lean_inc_ref(v_read_665_);
lean_inc(v_red_794_);
lean_inc_ref(v_red_792_);
v___x_811_ = lean_apply_4(v_read_665_, v___x_810_, v_red_792_, v_red_794_, v_snd_807_);
v_g_731_ = v_green_809_;
v_result_732_ = v___x_811_;
goto v___jp_730_;
}
case 1:
{
lean_object* v_sym_812_; 
v_sym_812_ = lean_ctor_get(v___x_808_, 0);
lean_inc(v_sym_812_);
lean_dec_ref_known(v___x_808_, 1);
v_sym_751_ = v_sym_812_;
v_r_u2081_752_ = v_snd_807_;
goto v___jp_750_;
}
default: 
{
lean_object* v_key_813_; uint32_t v_px_814_; lean_object* v___x_815_; lean_object* v___x_816_; lean_object* v___x_817_; lean_object* v___x_818_; lean_object* v___x_819_; lean_object* v___x_820_; 
lean_dec_ref(v_group_668_);
lean_dec_ref(v_read_665_);
v_key_813_ = lean_ctor_get(v___x_808_, 0);
lean_inc(v_key_813_);
lean_dec_ref_known(v___x_808_, 1);
v_px_814_ = lp_lean_x2dwebp_LeanWebP_ColorCache_lookup___redArg(v_cache_672_, v_key_813_);
lean_dec(v_key_813_);
v___x_815_ = lean_box_uint32(v_px_814_);
v___x_816_ = lean_array_fset(v_pixels_671_, v_pos_673_, v___x_815_);
v___x_817_ = lp_lean_x2dwebp_LeanWebP_Fast_ColorCache_insert(v_cs_664_, v_cache_672_, v_px_814_);
v___x_818_ = lean_unsigned_to_nat(1u);
v___x_819_ = lean_nat_add(v_pos_673_, v___x_818_);
lean_dec(v_pos_673_);
v___x_820_ = lean_apply_5(v_next_674_, v_snd_807_, v___x_816_, v___x_817_, v___x_819_, lean_box(0));
return v___x_820_;
}
}
}
}
case 1:
{
lean_object* v_codes_821_; lean_object* v_tables_822_; uint32_t v_g_823_; lean_object* v_red_824_; lean_object* v_red_825_; lean_object* v___x_826_; lean_object* v___x_827_; 
lean_dec_ref(v_cur_669_);
v_codes_821_ = lean_ctor_get(v_group_668_, 0);
v_tables_822_ = lean_ctor_get(v_group_668_, 1);
v_g_823_ = lean_ctor_get_uint32(v_stage_670_, 0);
lean_dec_ref_known(v_stage_670_, 0);
v_red_824_ = lean_ctor_get(v_codes_821_, 1);
v_red_825_ = lean_ctor_get(v_tables_822_, 1);
v___x_826_ = lean_unsigned_to_nat(256u);
lean_inc(v_red_825_);
lean_inc_ref(v_red_824_);
v___x_827_ = lean_apply_3(v_first_666_, v___x_826_, v_red_824_, v_red_825_);
v_g_731_ = v_g_823_;
v_result_732_ = v___x_827_;
goto v___jp_730_;
}
case 2:
{
lean_object* v_codes_828_; lean_object* v_tables_829_; uint32_t v_g_830_; lean_object* v_r_831_; lean_object* v_blue_832_; lean_object* v_blue_833_; lean_object* v___x_834_; lean_object* v___x_835_; 
lean_dec_ref(v_cur_669_);
v_codes_828_ = lean_ctor_get(v_group_668_, 0);
v_tables_829_ = lean_ctor_get(v_group_668_, 1);
v_g_830_ = lean_ctor_get_uint32(v_stage_670_, sizeof(void*)*1);
v_r_831_ = lean_ctor_get(v_stage_670_, 0);
lean_inc(v_r_831_);
lean_dec_ref_known(v_stage_670_, 1);
v_blue_832_ = lean_ctor_get(v_codes_828_, 2);
v_blue_833_ = lean_ctor_get(v_tables_829_, 2);
v___x_834_ = lean_unsigned_to_nat(256u);
lean_inc(v_blue_833_);
lean_inc_ref(v_blue_832_);
v___x_835_ = lean_apply_3(v_first_666_, v___x_834_, v_blue_832_, v_blue_833_);
v_g_710_ = v_g_830_;
v_red_711_ = v_r_831_;
v_result_712_ = v___x_835_;
goto v___jp_709_;
}
case 3:
{
lean_object* v_codes_836_; lean_object* v_tables_837_; uint32_t v_g_838_; lean_object* v_r_839_; lean_object* v_b_840_; lean_object* v_alpha_841_; lean_object* v_alpha_842_; lean_object* v___x_843_; lean_object* v___x_844_; 
lean_dec_ref(v_cur_669_);
lean_dec_ref(v_read_665_);
v_codes_836_ = lean_ctor_get(v_group_668_, 0);
lean_inc_ref(v_codes_836_);
v_tables_837_ = lean_ctor_get(v_group_668_, 1);
lean_inc_ref(v_tables_837_);
lean_dec_ref(v_group_668_);
v_g_838_ = lean_ctor_get_uint32(v_stage_670_, sizeof(void*)*2);
v_r_839_ = lean_ctor_get(v_stage_670_, 0);
lean_inc(v_r_839_);
v_b_840_ = lean_ctor_get(v_stage_670_, 1);
lean_inc(v_b_840_);
lean_dec_ref_known(v_stage_670_, 2);
v_alpha_841_ = lean_ctor_get(v_codes_836_, 3);
lean_inc_ref(v_alpha_841_);
lean_dec_ref(v_codes_836_);
v_alpha_842_ = lean_ctor_get(v_tables_837_, 3);
lean_inc(v_alpha_842_);
lean_dec_ref(v_tables_837_);
v___x_843_ = lean_unsigned_to_nat(256u);
v___x_844_ = lean_apply_3(v_first_666_, v___x_843_, v_alpha_841_, v_alpha_842_);
v_g_676_ = v_g_838_;
v_red_677_ = v_r_839_;
v_blue_678_ = v_b_840_;
v_result_679_ = v___x_844_;
goto v___jp_675_;
}
default: 
{
lean_object* v_sym_845_; 
lean_dec_ref(v_first_666_);
v_sym_845_ = lean_ctor_get(v_stage_670_, 0);
lean_inc(v_sym_845_);
lean_dec_ref_known(v_stage_670_, 1);
v_sym_751_ = v_sym_845_;
v_r_u2081_752_ = v_cur_669_;
goto v___jp_750_;
}
}
v___jp_675_:
{
if (lean_obj_tag(v_result_679_) == 0)
{
lean_object* v_a_680_; lean_object* v___x_682_; uint8_t v_isShared_683_; uint8_t v_isSharedCheck_687_; 
lean_dec(v_blue_678_);
lean_dec(v_red_677_);
lean_dec_ref(v_next_674_);
lean_dec(v_pos_673_);
lean_dec_ref(v_cache_672_);
lean_dec_ref(v_pixels_671_);
v_a_680_ = lean_ctor_get(v_result_679_, 0);
v_isSharedCheck_687_ = !lean_is_exclusive(v_result_679_);
if (v_isSharedCheck_687_ == 0)
{
v___x_682_ = v_result_679_;
v_isShared_683_ = v_isSharedCheck_687_;
goto v_resetjp_681_;
}
else
{
lean_inc(v_a_680_);
lean_dec(v_result_679_);
v___x_682_ = lean_box(0);
v_isShared_683_ = v_isSharedCheck_687_;
goto v_resetjp_681_;
}
v_resetjp_681_:
{
lean_object* v___x_685_; 
if (v_isShared_683_ == 0)
{
v___x_685_ = v___x_682_;
goto v_reusejp_684_;
}
else
{
lean_object* v_reuseFailAlloc_686_; 
v_reuseFailAlloc_686_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_686_, 0, v_a_680_);
v___x_685_ = v_reuseFailAlloc_686_;
goto v_reusejp_684_;
}
v_reusejp_684_:
{
return v___x_685_;
}
}
}
else
{
lean_object* v_a_688_; lean_object* v_fst_689_; lean_object* v_snd_690_; uint32_t v___x_691_; uint32_t v___x_692_; uint32_t v___x_693_; uint32_t v___x_694_; uint32_t v___x_695_; uint32_t v___x_696_; uint32_t v___x_697_; uint32_t v___x_698_; uint32_t v___x_699_; uint32_t v___x_700_; uint32_t v___x_701_; uint32_t v_px_702_; lean_object* v___x_703_; lean_object* v___x_704_; lean_object* v___x_705_; lean_object* v___x_706_; lean_object* v___x_707_; lean_object* v___x_708_; 
v_a_688_ = lean_ctor_get(v_result_679_, 0);
lean_inc(v_a_688_);
lean_dec_ref_known(v_result_679_, 1);
v_fst_689_ = lean_ctor_get(v_a_688_, 0);
lean_inc(v_fst_689_);
v_snd_690_ = lean_ctor_get(v_a_688_, 1);
lean_inc(v_snd_690_);
lean_dec(v_a_688_);
v___x_691_ = lean_uint32_of_nat(v_fst_689_);
lean_dec(v_fst_689_);
v___x_692_ = 24;
v___x_693_ = lean_uint32_shift_left(v___x_691_, v___x_692_);
v___x_694_ = lean_uint32_of_nat(v_red_677_);
lean_dec(v_red_677_);
v___x_695_ = 16;
v___x_696_ = lean_uint32_shift_left(v___x_694_, v___x_695_);
v___x_697_ = lean_uint32_lor(v___x_693_, v___x_696_);
v___x_698_ = 8;
v___x_699_ = lean_uint32_shift_left(v_g_676_, v___x_698_);
v___x_700_ = lean_uint32_lor(v___x_697_, v___x_699_);
v___x_701_ = lean_uint32_of_nat(v_blue_678_);
lean_dec(v_blue_678_);
v_px_702_ = lean_uint32_lor(v___x_700_, v___x_701_);
v___x_703_ = lean_box_uint32(v_px_702_);
v___x_704_ = lean_array_fset(v_pixels_671_, v_pos_673_, v___x_703_);
v___x_705_ = lp_lean_x2dwebp_LeanWebP_Fast_ColorCache_insert(v_cs_664_, v_cache_672_, v_px_702_);
v___x_706_ = lean_unsigned_to_nat(1u);
v___x_707_ = lean_nat_add(v_pos_673_, v___x_706_);
lean_dec(v_pos_673_);
v___x_708_ = lean_apply_5(v_next_674_, v_snd_690_, v___x_704_, v___x_705_, v___x_707_, lean_box(0));
return v___x_708_;
}
}
v___jp_709_:
{
if (lean_obj_tag(v_result_712_) == 0)
{
lean_object* v_a_713_; lean_object* v___x_715_; uint8_t v_isShared_716_; uint8_t v_isSharedCheck_720_; 
lean_dec(v_red_711_);
lean_dec_ref(v_next_674_);
lean_dec(v_pos_673_);
lean_dec_ref(v_cache_672_);
lean_dec_ref(v_pixels_671_);
lean_dec_ref(v_group_668_);
lean_dec_ref(v_read_665_);
v_a_713_ = lean_ctor_get(v_result_712_, 0);
v_isSharedCheck_720_ = !lean_is_exclusive(v_result_712_);
if (v_isSharedCheck_720_ == 0)
{
v___x_715_ = v_result_712_;
v_isShared_716_ = v_isSharedCheck_720_;
goto v_resetjp_714_;
}
else
{
lean_inc(v_a_713_);
lean_dec(v_result_712_);
v___x_715_ = lean_box(0);
v_isShared_716_ = v_isSharedCheck_720_;
goto v_resetjp_714_;
}
v_resetjp_714_:
{
lean_object* v___x_718_; 
if (v_isShared_716_ == 0)
{
v___x_718_ = v___x_715_;
goto v_reusejp_717_;
}
else
{
lean_object* v_reuseFailAlloc_719_; 
v_reuseFailAlloc_719_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_719_, 0, v_a_713_);
v___x_718_ = v_reuseFailAlloc_719_;
goto v_reusejp_717_;
}
v_reusejp_717_:
{
return v___x_718_;
}
}
}
else
{
lean_object* v_a_721_; lean_object* v_codes_722_; lean_object* v_tables_723_; lean_object* v_fst_724_; lean_object* v_snd_725_; lean_object* v_alpha_726_; lean_object* v_alpha_727_; lean_object* v___x_728_; lean_object* v___x_729_; 
v_a_721_ = lean_ctor_get(v_result_712_, 0);
lean_inc(v_a_721_);
lean_dec_ref_known(v_result_712_, 1);
v_codes_722_ = lean_ctor_get(v_group_668_, 0);
lean_inc_ref(v_codes_722_);
v_tables_723_ = lean_ctor_get(v_group_668_, 1);
lean_inc_ref(v_tables_723_);
lean_dec_ref(v_group_668_);
v_fst_724_ = lean_ctor_get(v_a_721_, 0);
lean_inc(v_fst_724_);
v_snd_725_ = lean_ctor_get(v_a_721_, 1);
lean_inc(v_snd_725_);
lean_dec(v_a_721_);
v_alpha_726_ = lean_ctor_get(v_codes_722_, 3);
lean_inc_ref(v_alpha_726_);
lean_dec_ref(v_codes_722_);
v_alpha_727_ = lean_ctor_get(v_tables_723_, 3);
lean_inc(v_alpha_727_);
lean_dec_ref(v_tables_723_);
v___x_728_ = lean_unsigned_to_nat(256u);
v___x_729_ = lean_apply_4(v_read_665_, v___x_728_, v_alpha_726_, v_alpha_727_, v_snd_725_);
v_g_676_ = v_g_710_;
v_red_677_ = v_red_711_;
v_blue_678_ = v_fst_724_;
v_result_679_ = v___x_729_;
goto v___jp_675_;
}
}
v___jp_730_:
{
if (lean_obj_tag(v_result_732_) == 0)
{
lean_object* v_a_733_; lean_object* v___x_735_; uint8_t v_isShared_736_; uint8_t v_isSharedCheck_740_; 
lean_dec_ref(v_next_674_);
lean_dec(v_pos_673_);
lean_dec_ref(v_cache_672_);
lean_dec_ref(v_pixels_671_);
lean_dec_ref(v_group_668_);
lean_dec_ref(v_read_665_);
v_a_733_ = lean_ctor_get(v_result_732_, 0);
v_isSharedCheck_740_ = !lean_is_exclusive(v_result_732_);
if (v_isSharedCheck_740_ == 0)
{
v___x_735_ = v_result_732_;
v_isShared_736_ = v_isSharedCheck_740_;
goto v_resetjp_734_;
}
else
{
lean_inc(v_a_733_);
lean_dec(v_result_732_);
v___x_735_ = lean_box(0);
v_isShared_736_ = v_isSharedCheck_740_;
goto v_resetjp_734_;
}
v_resetjp_734_:
{
lean_object* v___x_738_; 
if (v_isShared_736_ == 0)
{
v___x_738_ = v___x_735_;
goto v_reusejp_737_;
}
else
{
lean_object* v_reuseFailAlloc_739_; 
v_reuseFailAlloc_739_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_739_, 0, v_a_733_);
v___x_738_ = v_reuseFailAlloc_739_;
goto v_reusejp_737_;
}
v_reusejp_737_:
{
return v___x_738_;
}
}
}
else
{
lean_object* v_a_741_; lean_object* v_codes_742_; lean_object* v_tables_743_; lean_object* v_fst_744_; lean_object* v_snd_745_; lean_object* v_blue_746_; lean_object* v_blue_747_; lean_object* v___x_748_; lean_object* v___x_749_; 
v_a_741_ = lean_ctor_get(v_result_732_, 0);
lean_inc(v_a_741_);
lean_dec_ref_known(v_result_732_, 1);
v_codes_742_ = lean_ctor_get(v_group_668_, 0);
v_tables_743_ = lean_ctor_get(v_group_668_, 1);
v_fst_744_ = lean_ctor_get(v_a_741_, 0);
lean_inc(v_fst_744_);
v_snd_745_ = lean_ctor_get(v_a_741_, 1);
lean_inc(v_snd_745_);
lean_dec(v_a_741_);
v_blue_746_ = lean_ctor_get(v_codes_742_, 2);
v_blue_747_ = lean_ctor_get(v_tables_743_, 2);
v___x_748_ = lean_unsigned_to_nat(256u);
lean_inc_ref(v_read_665_);
lean_inc(v_blue_747_);
lean_inc_ref(v_blue_746_);
v___x_749_ = lean_apply_4(v_read_665_, v___x_748_, v_blue_746_, v_blue_747_, v_snd_745_);
v_g_710_ = v_g_731_;
v_red_711_ = v_fst_744_;
v_result_712_ = v___x_749_;
goto v___jp_709_;
}
}
v___jp_750_:
{
lean_object* v___x_753_; 
v___x_753_ = lp_lean_x2dwebp_LeanWebP_Lz77_prefixValue___redArg(v_b_662_, v_sym_751_, v_r_u2081_752_);
lean_dec(v_sym_751_);
if (lean_obj_tag(v___x_753_) == 0)
{
lean_object* v___x_754_; 
lean_dec_ref_known(v___x_753_, 1);
lean_dec_ref(v_next_674_);
lean_dec(v_pos_673_);
lean_dec_ref(v_cache_672_);
lean_dec_ref(v_pixels_671_);
lean_dec_ref(v_group_668_);
lean_dec_ref(v_read_665_);
v___x_754_ = ((lean_object*)(lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__0));
return v___x_754_;
}
else
{
lean_object* v_a_755_; lean_object* v_codes_756_; lean_object* v_tables_757_; lean_object* v_fst_758_; lean_object* v_snd_759_; lean_object* v_dist_760_; lean_object* v_dist_761_; lean_object* v___x_762_; lean_object* v___x_763_; 
v_a_755_ = lean_ctor_get(v___x_753_, 0);
lean_inc(v_a_755_);
lean_dec_ref_known(v___x_753_, 1);
v_codes_756_ = lean_ctor_get(v_group_668_, 0);
lean_inc_ref(v_codes_756_);
v_tables_757_ = lean_ctor_get(v_group_668_, 1);
lean_inc_ref(v_tables_757_);
lean_dec_ref(v_group_668_);
v_fst_758_ = lean_ctor_get(v_a_755_, 0);
lean_inc(v_fst_758_);
v_snd_759_ = lean_ctor_get(v_a_755_, 1);
lean_inc(v_snd_759_);
lean_dec(v_a_755_);
v_dist_760_ = lean_ctor_get(v_codes_756_, 4);
lean_inc_ref(v_dist_760_);
lean_dec_ref(v_codes_756_);
v_dist_761_ = lean_ctor_get(v_tables_757_, 4);
lean_inc(v_dist_761_);
lean_dec_ref(v_tables_757_);
v___x_762_ = lean_unsigned_to_nat(40u);
v___x_763_ = lean_apply_4(v_read_665_, v___x_762_, v_dist_760_, v_dist_761_, v_snd_759_);
if (lean_obj_tag(v___x_763_) == 0)
{
lean_object* v_a_764_; lean_object* v___x_766_; uint8_t v_isShared_767_; uint8_t v_isSharedCheck_771_; 
lean_dec(v_fst_758_);
lean_dec_ref(v_next_674_);
lean_dec(v_pos_673_);
lean_dec_ref(v_cache_672_);
lean_dec_ref(v_pixels_671_);
v_a_764_ = lean_ctor_get(v___x_763_, 0);
v_isSharedCheck_771_ = !lean_is_exclusive(v___x_763_);
if (v_isSharedCheck_771_ == 0)
{
v___x_766_ = v___x_763_;
v_isShared_767_ = v_isSharedCheck_771_;
goto v_resetjp_765_;
}
else
{
lean_inc(v_a_764_);
lean_dec(v___x_763_);
v___x_766_ = lean_box(0);
v_isShared_767_ = v_isSharedCheck_771_;
goto v_resetjp_765_;
}
v_resetjp_765_:
{
lean_object* v___x_769_; 
if (v_isShared_767_ == 0)
{
v___x_769_ = v___x_766_;
goto v_reusejp_768_;
}
else
{
lean_object* v_reuseFailAlloc_770_; 
v_reuseFailAlloc_770_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_770_, 0, v_a_764_);
v___x_769_ = v_reuseFailAlloc_770_;
goto v_reusejp_768_;
}
v_reusejp_768_:
{
return v___x_769_;
}
}
}
else
{
lean_object* v_a_772_; lean_object* v_fst_773_; lean_object* v_snd_774_; lean_object* v___x_775_; 
v_a_772_ = lean_ctor_get(v___x_763_, 0);
lean_inc(v_a_772_);
lean_dec_ref_known(v___x_763_, 1);
v_fst_773_ = lean_ctor_get(v_a_772_, 0);
lean_inc(v_fst_773_);
v_snd_774_ = lean_ctor_get(v_a_772_, 1);
lean_inc(v_snd_774_);
lean_dec(v_a_772_);
v___x_775_ = lp_lean_x2dwebp_LeanWebP_Lz77_prefixValue___redArg(v_b_662_, v_fst_773_, v_snd_774_);
lean_dec(v_fst_773_);
if (lean_obj_tag(v___x_775_) == 0)
{
lean_object* v___x_776_; 
lean_dec_ref_known(v___x_775_, 1);
lean_dec(v_fst_758_);
lean_dec_ref(v_next_674_);
lean_dec(v_pos_673_);
lean_dec_ref(v_cache_672_);
lean_dec_ref(v_pixels_671_);
v___x_776_ = ((lean_object*)(lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__0));
return v___x_776_;
}
else
{
lean_object* v_a_777_; lean_object* v_fst_778_; lean_object* v_snd_779_; lean_object* v_dist_780_; uint8_t v___x_781_; 
v_a_777_ = lean_ctor_get(v___x_775_, 0);
lean_inc(v_a_777_);
lean_dec_ref_known(v___x_775_, 1);
v_fst_778_ = lean_ctor_get(v_a_777_, 0);
lean_inc(v_fst_778_);
v_snd_779_ = lean_ctor_get(v_a_777_, 1);
lean_inc(v_snd_779_);
lean_dec(v_a_777_);
v_dist_780_ = lp_lean_x2dwebp_LeanWebP_Lz77_planeCodeToDistance___redArg(v_width_667_, v_fst_778_);
lean_dec(v_fst_778_);
v___x_781_ = lean_nat_dec_le(v_dist_780_, v_pos_673_);
if (v___x_781_ == 0)
{
lean_object* v___x_782_; 
lean_dec(v_dist_780_);
lean_dec(v_snd_779_);
lean_dec(v_fst_758_);
lean_dec_ref(v_next_674_);
lean_dec(v_pos_673_);
lean_dec_ref(v_cache_672_);
lean_dec_ref(v_pixels_671_);
v___x_782_ = ((lean_object*)(lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__3));
return v___x_782_;
}
else
{
lean_object* v___x_783_; uint8_t v___x_784_; 
v___x_783_ = lean_nat_add(v_pos_673_, v_fst_758_);
v___x_784_ = lean_nat_dec_le(v___x_783_, v_n_663_);
if (v___x_784_ == 0)
{
lean_object* v___x_785_; 
lean_dec(v___x_783_);
lean_dec(v_dist_780_);
lean_dec(v_snd_779_);
lean_dec(v_fst_758_);
lean_dec_ref(v_next_674_);
lean_dec(v_pos_673_);
lean_dec_ref(v_cache_672_);
lean_dec_ref(v_pixels_671_);
v___x_785_ = ((lean_object*)(lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__6));
return v___x_785_;
}
else
{
lean_object* v_copied_786_; lean_object* v___x_787_; lean_object* v___x_788_; 
lean_inc(v_fst_758_);
lean_inc(v_pos_673_);
v_copied_786_ = lp_lean_x2dwebp_LeanWebP_WordCopy_copy___redArg(v_pixels_671_, v_pos_673_, v_dist_780_, v_fst_758_);
lean_dec(v_dist_780_);
v___x_787_ = lp_lean_x2dwebp_LeanWebP_Fast_RunSlots_insertRun___redArg(v_cs_664_, v_cache_672_, v_copied_786_, v_pos_673_, v_fst_758_);
v___x_788_ = lean_apply_5(v_next_674_, v_snd_779_, v_copied_786_, v___x_787_, v___x_783_, lean_box(0));
return v___x_788_;
}
}
}
}
}
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___boxed(lean_object* v_b_846_, lean_object* v_n_847_, lean_object* v_cs_848_, lean_object* v_read_849_, lean_object* v_first_850_, lean_object* v_width_851_, lean_object* v_group_852_, lean_object* v_cur_853_, lean_object* v_stage_854_, lean_object* v_pixels_855_, lean_object* v_cache_856_, lean_object* v_pos_857_, lean_object* v_next_858_){
_start:
{
lean_object* v_res_859_; 
v_res_859_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg(v_b_846_, v_n_847_, v_cs_848_, v_read_849_, v_first_850_, v_width_851_, v_group_852_, v_cur_853_, v_stage_854_, v_pixels_855_, v_cache_856_, v_pos_857_, v_next_858_);
lean_dec(v_width_851_);
lean_dec(v_cs_848_);
lean_dec(v_n_847_);
lean_dec_ref(v_b_846_);
return v_res_859_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith(lean_object* v_b_860_, lean_object* v_n_861_, lean_object* v_cs_862_, lean_object* v_read_863_, lean_object* v_first_864_, lean_object* v_width_865_, lean_object* v_group_866_, lean_object* v_cur_867_, lean_object* v_stage_868_, lean_object* v_pixels_869_, lean_object* v_cache_870_, lean_object* v_pos_871_, lean_object* v_hp_872_, lean_object* v_next_873_){
_start:
{
uint32_t v_g_875_; lean_object* v_red_876_; lean_object* v_blue_877_; lean_object* v_result_878_; uint32_t v_g_909_; lean_object* v_red_910_; lean_object* v_result_911_; uint32_t v_g_930_; lean_object* v_result_931_; lean_object* v_sym_950_; lean_object* v_r_u2081_951_; 
switch(lean_obj_tag(v_stage_868_))
{
case 0:
{
lean_object* v_codes_988_; lean_object* v_tables_989_; lean_object* v_green_990_; lean_object* v_red_991_; lean_object* v_green_992_; lean_object* v_red_993_; lean_object* v___x_994_; lean_object* v___x_995_; 
lean_dec_ref(v_cur_867_);
v_codes_988_ = lean_ctor_get(v_group_866_, 0);
v_tables_989_ = lean_ctor_get(v_group_866_, 1);
v_green_990_ = lean_ctor_get(v_codes_988_, 0);
v_red_991_ = lean_ctor_get(v_codes_988_, 1);
v_green_992_ = lean_ctor_get(v_tables_989_, 0);
v_red_993_ = lean_ctor_get(v_tables_989_, 1);
v___x_994_ = lp_lean_x2dwebp_LeanWebP_greenAlphabetSize(v_cs_862_);
lean_inc(v_green_992_);
lean_inc_ref(v_green_990_);
v___x_995_ = lean_apply_3(v_first_864_, v___x_994_, v_green_990_, v_green_992_);
if (lean_obj_tag(v___x_995_) == 0)
{
lean_object* v_a_996_; lean_object* v___x_998_; uint8_t v_isShared_999_; uint8_t v_isSharedCheck_1003_; 
lean_dec_ref(v_next_873_);
lean_dec(v_pos_871_);
lean_dec_ref(v_cache_870_);
lean_dec_ref(v_pixels_869_);
lean_dec_ref(v_group_866_);
lean_dec_ref(v_read_863_);
v_a_996_ = lean_ctor_get(v___x_995_, 0);
v_isSharedCheck_1003_ = !lean_is_exclusive(v___x_995_);
if (v_isSharedCheck_1003_ == 0)
{
v___x_998_ = v___x_995_;
v_isShared_999_ = v_isSharedCheck_1003_;
goto v_resetjp_997_;
}
else
{
lean_inc(v_a_996_);
lean_dec(v___x_995_);
v___x_998_ = lean_box(0);
v_isShared_999_ = v_isSharedCheck_1003_;
goto v_resetjp_997_;
}
v_resetjp_997_:
{
lean_object* v___x_1001_; 
if (v_isShared_999_ == 0)
{
v___x_1001_ = v___x_998_;
goto v_reusejp_1000_;
}
else
{
lean_object* v_reuseFailAlloc_1002_; 
v_reuseFailAlloc_1002_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1002_, 0, v_a_996_);
v___x_1001_ = v_reuseFailAlloc_1002_;
goto v_reusejp_1000_;
}
v_reusejp_1000_:
{
return v___x_1001_;
}
}
}
else
{
lean_object* v_a_1004_; lean_object* v_fst_1005_; lean_object* v_snd_1006_; lean_object* v___x_1007_; 
v_a_1004_ = lean_ctor_get(v___x_995_, 0);
lean_inc(v_a_1004_);
lean_dec_ref_known(v___x_995_, 1);
v_fst_1005_ = lean_ctor_get(v_a_1004_, 0);
lean_inc(v_fst_1005_);
v_snd_1006_ = lean_ctor_get(v_a_1004_, 1);
lean_inc(v_snd_1006_);
lean_dec(v_a_1004_);
v___x_1007_ = lp_lean_x2dwebp_LeanWebP_classifyGreen___redArg(v_fst_1005_);
lean_dec(v_fst_1005_);
switch(lean_obj_tag(v___x_1007_))
{
case 0:
{
uint32_t v_green_1008_; lean_object* v___x_1009_; lean_object* v___x_1010_; 
v_green_1008_ = lean_ctor_get_uint32(v___x_1007_, 0);
lean_dec_ref_known(v___x_1007_, 0);
v___x_1009_ = lean_unsigned_to_nat(256u);
lean_inc_ref(v_read_863_);
lean_inc(v_red_993_);
lean_inc_ref(v_red_991_);
v___x_1010_ = lean_apply_4(v_read_863_, v___x_1009_, v_red_991_, v_red_993_, v_snd_1006_);
v_g_930_ = v_green_1008_;
v_result_931_ = v___x_1010_;
goto v___jp_929_;
}
case 1:
{
lean_object* v_sym_1011_; 
v_sym_1011_ = lean_ctor_get(v___x_1007_, 0);
lean_inc(v_sym_1011_);
lean_dec_ref_known(v___x_1007_, 1);
v_sym_950_ = v_sym_1011_;
v_r_u2081_951_ = v_snd_1006_;
goto v___jp_949_;
}
default: 
{
lean_object* v_key_1012_; uint32_t v_px_1013_; lean_object* v___x_1014_; lean_object* v___x_1015_; lean_object* v___x_1016_; lean_object* v___x_1017_; lean_object* v___x_1018_; lean_object* v___x_1019_; 
lean_dec_ref(v_group_866_);
lean_dec_ref(v_read_863_);
v_key_1012_ = lean_ctor_get(v___x_1007_, 0);
lean_inc(v_key_1012_);
lean_dec_ref_known(v___x_1007_, 1);
v_px_1013_ = lp_lean_x2dwebp_LeanWebP_ColorCache_lookup___redArg(v_cache_870_, v_key_1012_);
lean_dec(v_key_1012_);
v___x_1014_ = lean_box_uint32(v_px_1013_);
v___x_1015_ = lean_array_fset(v_pixels_869_, v_pos_871_, v___x_1014_);
v___x_1016_ = lp_lean_x2dwebp_LeanWebP_Fast_ColorCache_insert(v_cs_862_, v_cache_870_, v_px_1013_);
v___x_1017_ = lean_unsigned_to_nat(1u);
v___x_1018_ = lean_nat_add(v_pos_871_, v___x_1017_);
lean_dec(v_pos_871_);
v___x_1019_ = lean_apply_5(v_next_873_, v_snd_1006_, v___x_1015_, v___x_1016_, v___x_1018_, lean_box(0));
return v___x_1019_;
}
}
}
}
case 1:
{
lean_object* v_codes_1020_; lean_object* v_tables_1021_; uint32_t v_g_1022_; lean_object* v_red_1023_; lean_object* v_red_1024_; lean_object* v___x_1025_; lean_object* v___x_1026_; 
lean_dec_ref(v_cur_867_);
v_codes_1020_ = lean_ctor_get(v_group_866_, 0);
v_tables_1021_ = lean_ctor_get(v_group_866_, 1);
v_g_1022_ = lean_ctor_get_uint32(v_stage_868_, 0);
lean_dec_ref_known(v_stage_868_, 0);
v_red_1023_ = lean_ctor_get(v_codes_1020_, 1);
v_red_1024_ = lean_ctor_get(v_tables_1021_, 1);
v___x_1025_ = lean_unsigned_to_nat(256u);
lean_inc(v_red_1024_);
lean_inc_ref(v_red_1023_);
v___x_1026_ = lean_apply_3(v_first_864_, v___x_1025_, v_red_1023_, v_red_1024_);
v_g_930_ = v_g_1022_;
v_result_931_ = v___x_1026_;
goto v___jp_929_;
}
case 2:
{
lean_object* v_codes_1027_; lean_object* v_tables_1028_; uint32_t v_g_1029_; lean_object* v_r_1030_; lean_object* v_blue_1031_; lean_object* v_blue_1032_; lean_object* v___x_1033_; lean_object* v___x_1034_; 
lean_dec_ref(v_cur_867_);
v_codes_1027_ = lean_ctor_get(v_group_866_, 0);
v_tables_1028_ = lean_ctor_get(v_group_866_, 1);
v_g_1029_ = lean_ctor_get_uint32(v_stage_868_, sizeof(void*)*1);
v_r_1030_ = lean_ctor_get(v_stage_868_, 0);
lean_inc(v_r_1030_);
lean_dec_ref_known(v_stage_868_, 1);
v_blue_1031_ = lean_ctor_get(v_codes_1027_, 2);
v_blue_1032_ = lean_ctor_get(v_tables_1028_, 2);
v___x_1033_ = lean_unsigned_to_nat(256u);
lean_inc(v_blue_1032_);
lean_inc_ref(v_blue_1031_);
v___x_1034_ = lean_apply_3(v_first_864_, v___x_1033_, v_blue_1031_, v_blue_1032_);
v_g_909_ = v_g_1029_;
v_red_910_ = v_r_1030_;
v_result_911_ = v___x_1034_;
goto v___jp_908_;
}
case 3:
{
lean_object* v_codes_1035_; lean_object* v_tables_1036_; uint32_t v_g_1037_; lean_object* v_r_1038_; lean_object* v_b_1039_; lean_object* v_alpha_1040_; lean_object* v_alpha_1041_; lean_object* v___x_1042_; lean_object* v___x_1043_; 
lean_dec_ref(v_cur_867_);
lean_dec_ref(v_read_863_);
v_codes_1035_ = lean_ctor_get(v_group_866_, 0);
lean_inc_ref(v_codes_1035_);
v_tables_1036_ = lean_ctor_get(v_group_866_, 1);
lean_inc_ref(v_tables_1036_);
lean_dec_ref(v_group_866_);
v_g_1037_ = lean_ctor_get_uint32(v_stage_868_, sizeof(void*)*2);
v_r_1038_ = lean_ctor_get(v_stage_868_, 0);
lean_inc(v_r_1038_);
v_b_1039_ = lean_ctor_get(v_stage_868_, 1);
lean_inc(v_b_1039_);
lean_dec_ref_known(v_stage_868_, 2);
v_alpha_1040_ = lean_ctor_get(v_codes_1035_, 3);
lean_inc_ref(v_alpha_1040_);
lean_dec_ref(v_codes_1035_);
v_alpha_1041_ = lean_ctor_get(v_tables_1036_, 3);
lean_inc(v_alpha_1041_);
lean_dec_ref(v_tables_1036_);
v___x_1042_ = lean_unsigned_to_nat(256u);
v___x_1043_ = lean_apply_3(v_first_864_, v___x_1042_, v_alpha_1040_, v_alpha_1041_);
v_g_875_ = v_g_1037_;
v_red_876_ = v_r_1038_;
v_blue_877_ = v_b_1039_;
v_result_878_ = v___x_1043_;
goto v___jp_874_;
}
default: 
{
lean_object* v_sym_1044_; 
lean_dec_ref(v_first_864_);
v_sym_1044_ = lean_ctor_get(v_stage_868_, 0);
lean_inc(v_sym_1044_);
lean_dec_ref_known(v_stage_868_, 1);
v_sym_950_ = v_sym_1044_;
v_r_u2081_951_ = v_cur_867_;
goto v___jp_949_;
}
}
v___jp_874_:
{
if (lean_obj_tag(v_result_878_) == 0)
{
lean_object* v_a_879_; lean_object* v___x_881_; uint8_t v_isShared_882_; uint8_t v_isSharedCheck_886_; 
lean_dec(v_blue_877_);
lean_dec(v_red_876_);
lean_dec_ref(v_next_873_);
lean_dec(v_pos_871_);
lean_dec_ref(v_cache_870_);
lean_dec_ref(v_pixels_869_);
v_a_879_ = lean_ctor_get(v_result_878_, 0);
v_isSharedCheck_886_ = !lean_is_exclusive(v_result_878_);
if (v_isSharedCheck_886_ == 0)
{
v___x_881_ = v_result_878_;
v_isShared_882_ = v_isSharedCheck_886_;
goto v_resetjp_880_;
}
else
{
lean_inc(v_a_879_);
lean_dec(v_result_878_);
v___x_881_ = lean_box(0);
v_isShared_882_ = v_isSharedCheck_886_;
goto v_resetjp_880_;
}
v_resetjp_880_:
{
lean_object* v___x_884_; 
if (v_isShared_882_ == 0)
{
v___x_884_ = v___x_881_;
goto v_reusejp_883_;
}
else
{
lean_object* v_reuseFailAlloc_885_; 
v_reuseFailAlloc_885_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_885_, 0, v_a_879_);
v___x_884_ = v_reuseFailAlloc_885_;
goto v_reusejp_883_;
}
v_reusejp_883_:
{
return v___x_884_;
}
}
}
else
{
lean_object* v_a_887_; lean_object* v_fst_888_; lean_object* v_snd_889_; uint32_t v___x_890_; uint32_t v___x_891_; uint32_t v___x_892_; uint32_t v___x_893_; uint32_t v___x_894_; uint32_t v___x_895_; uint32_t v___x_896_; uint32_t v___x_897_; uint32_t v___x_898_; uint32_t v___x_899_; uint32_t v___x_900_; uint32_t v_px_901_; lean_object* v___x_902_; lean_object* v___x_903_; lean_object* v___x_904_; lean_object* v___x_905_; lean_object* v___x_906_; lean_object* v___x_907_; 
v_a_887_ = lean_ctor_get(v_result_878_, 0);
lean_inc(v_a_887_);
lean_dec_ref_known(v_result_878_, 1);
v_fst_888_ = lean_ctor_get(v_a_887_, 0);
lean_inc(v_fst_888_);
v_snd_889_ = lean_ctor_get(v_a_887_, 1);
lean_inc(v_snd_889_);
lean_dec(v_a_887_);
v___x_890_ = lean_uint32_of_nat(v_fst_888_);
lean_dec(v_fst_888_);
v___x_891_ = 24;
v___x_892_ = lean_uint32_shift_left(v___x_890_, v___x_891_);
v___x_893_ = lean_uint32_of_nat(v_red_876_);
lean_dec(v_red_876_);
v___x_894_ = 16;
v___x_895_ = lean_uint32_shift_left(v___x_893_, v___x_894_);
v___x_896_ = lean_uint32_lor(v___x_892_, v___x_895_);
v___x_897_ = 8;
v___x_898_ = lean_uint32_shift_left(v_g_875_, v___x_897_);
v___x_899_ = lean_uint32_lor(v___x_896_, v___x_898_);
v___x_900_ = lean_uint32_of_nat(v_blue_877_);
lean_dec(v_blue_877_);
v_px_901_ = lean_uint32_lor(v___x_899_, v___x_900_);
v___x_902_ = lean_box_uint32(v_px_901_);
v___x_903_ = lean_array_fset(v_pixels_869_, v_pos_871_, v___x_902_);
v___x_904_ = lp_lean_x2dwebp_LeanWebP_Fast_ColorCache_insert(v_cs_862_, v_cache_870_, v_px_901_);
v___x_905_ = lean_unsigned_to_nat(1u);
v___x_906_ = lean_nat_add(v_pos_871_, v___x_905_);
lean_dec(v_pos_871_);
v___x_907_ = lean_apply_5(v_next_873_, v_snd_889_, v___x_903_, v___x_904_, v___x_906_, lean_box(0));
return v___x_907_;
}
}
v___jp_908_:
{
if (lean_obj_tag(v_result_911_) == 0)
{
lean_object* v_a_912_; lean_object* v___x_914_; uint8_t v_isShared_915_; uint8_t v_isSharedCheck_919_; 
lean_dec(v_red_910_);
lean_dec_ref(v_next_873_);
lean_dec(v_pos_871_);
lean_dec_ref(v_cache_870_);
lean_dec_ref(v_pixels_869_);
lean_dec_ref(v_group_866_);
lean_dec_ref(v_read_863_);
v_a_912_ = lean_ctor_get(v_result_911_, 0);
v_isSharedCheck_919_ = !lean_is_exclusive(v_result_911_);
if (v_isSharedCheck_919_ == 0)
{
v___x_914_ = v_result_911_;
v_isShared_915_ = v_isSharedCheck_919_;
goto v_resetjp_913_;
}
else
{
lean_inc(v_a_912_);
lean_dec(v_result_911_);
v___x_914_ = lean_box(0);
v_isShared_915_ = v_isSharedCheck_919_;
goto v_resetjp_913_;
}
v_resetjp_913_:
{
lean_object* v___x_917_; 
if (v_isShared_915_ == 0)
{
v___x_917_ = v___x_914_;
goto v_reusejp_916_;
}
else
{
lean_object* v_reuseFailAlloc_918_; 
v_reuseFailAlloc_918_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_918_, 0, v_a_912_);
v___x_917_ = v_reuseFailAlloc_918_;
goto v_reusejp_916_;
}
v_reusejp_916_:
{
return v___x_917_;
}
}
}
else
{
lean_object* v_a_920_; lean_object* v_codes_921_; lean_object* v_tables_922_; lean_object* v_fst_923_; lean_object* v_snd_924_; lean_object* v_alpha_925_; lean_object* v_alpha_926_; lean_object* v___x_927_; lean_object* v___x_928_; 
v_a_920_ = lean_ctor_get(v_result_911_, 0);
lean_inc(v_a_920_);
lean_dec_ref_known(v_result_911_, 1);
v_codes_921_ = lean_ctor_get(v_group_866_, 0);
lean_inc_ref(v_codes_921_);
v_tables_922_ = lean_ctor_get(v_group_866_, 1);
lean_inc_ref(v_tables_922_);
lean_dec_ref(v_group_866_);
v_fst_923_ = lean_ctor_get(v_a_920_, 0);
lean_inc(v_fst_923_);
v_snd_924_ = lean_ctor_get(v_a_920_, 1);
lean_inc(v_snd_924_);
lean_dec(v_a_920_);
v_alpha_925_ = lean_ctor_get(v_codes_921_, 3);
lean_inc_ref(v_alpha_925_);
lean_dec_ref(v_codes_921_);
v_alpha_926_ = lean_ctor_get(v_tables_922_, 3);
lean_inc(v_alpha_926_);
lean_dec_ref(v_tables_922_);
v___x_927_ = lean_unsigned_to_nat(256u);
v___x_928_ = lean_apply_4(v_read_863_, v___x_927_, v_alpha_925_, v_alpha_926_, v_snd_924_);
v_g_875_ = v_g_909_;
v_red_876_ = v_red_910_;
v_blue_877_ = v_fst_923_;
v_result_878_ = v___x_928_;
goto v___jp_874_;
}
}
v___jp_929_:
{
if (lean_obj_tag(v_result_931_) == 0)
{
lean_object* v_a_932_; lean_object* v___x_934_; uint8_t v_isShared_935_; uint8_t v_isSharedCheck_939_; 
lean_dec_ref(v_next_873_);
lean_dec(v_pos_871_);
lean_dec_ref(v_cache_870_);
lean_dec_ref(v_pixels_869_);
lean_dec_ref(v_group_866_);
lean_dec_ref(v_read_863_);
v_a_932_ = lean_ctor_get(v_result_931_, 0);
v_isSharedCheck_939_ = !lean_is_exclusive(v_result_931_);
if (v_isSharedCheck_939_ == 0)
{
v___x_934_ = v_result_931_;
v_isShared_935_ = v_isSharedCheck_939_;
goto v_resetjp_933_;
}
else
{
lean_inc(v_a_932_);
lean_dec(v_result_931_);
v___x_934_ = lean_box(0);
v_isShared_935_ = v_isSharedCheck_939_;
goto v_resetjp_933_;
}
v_resetjp_933_:
{
lean_object* v___x_937_; 
if (v_isShared_935_ == 0)
{
v___x_937_ = v___x_934_;
goto v_reusejp_936_;
}
else
{
lean_object* v_reuseFailAlloc_938_; 
v_reuseFailAlloc_938_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_938_, 0, v_a_932_);
v___x_937_ = v_reuseFailAlloc_938_;
goto v_reusejp_936_;
}
v_reusejp_936_:
{
return v___x_937_;
}
}
}
else
{
lean_object* v_a_940_; lean_object* v_codes_941_; lean_object* v_tables_942_; lean_object* v_fst_943_; lean_object* v_snd_944_; lean_object* v_blue_945_; lean_object* v_blue_946_; lean_object* v___x_947_; lean_object* v___x_948_; 
v_a_940_ = lean_ctor_get(v_result_931_, 0);
lean_inc(v_a_940_);
lean_dec_ref_known(v_result_931_, 1);
v_codes_941_ = lean_ctor_get(v_group_866_, 0);
v_tables_942_ = lean_ctor_get(v_group_866_, 1);
v_fst_943_ = lean_ctor_get(v_a_940_, 0);
lean_inc(v_fst_943_);
v_snd_944_ = lean_ctor_get(v_a_940_, 1);
lean_inc(v_snd_944_);
lean_dec(v_a_940_);
v_blue_945_ = lean_ctor_get(v_codes_941_, 2);
v_blue_946_ = lean_ctor_get(v_tables_942_, 2);
v___x_947_ = lean_unsigned_to_nat(256u);
lean_inc_ref(v_read_863_);
lean_inc(v_blue_946_);
lean_inc_ref(v_blue_945_);
v___x_948_ = lean_apply_4(v_read_863_, v___x_947_, v_blue_945_, v_blue_946_, v_snd_944_);
v_g_909_ = v_g_930_;
v_red_910_ = v_fst_943_;
v_result_911_ = v___x_948_;
goto v___jp_908_;
}
}
v___jp_949_:
{
lean_object* v___x_952_; 
v___x_952_ = lp_lean_x2dwebp_LeanWebP_Lz77_prefixValue___redArg(v_b_860_, v_sym_950_, v_r_u2081_951_);
lean_dec(v_sym_950_);
if (lean_obj_tag(v___x_952_) == 0)
{
lean_object* v___x_953_; 
lean_dec_ref_known(v___x_952_, 1);
lean_dec_ref(v_next_873_);
lean_dec(v_pos_871_);
lean_dec_ref(v_cache_870_);
lean_dec_ref(v_pixels_869_);
lean_dec_ref(v_group_866_);
lean_dec_ref(v_read_863_);
v___x_953_ = ((lean_object*)(lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__0));
return v___x_953_;
}
else
{
lean_object* v_a_954_; lean_object* v_codes_955_; lean_object* v_tables_956_; lean_object* v_fst_957_; lean_object* v_snd_958_; lean_object* v_dist_959_; lean_object* v_dist_960_; lean_object* v___x_961_; lean_object* v___x_962_; 
v_a_954_ = lean_ctor_get(v___x_952_, 0);
lean_inc(v_a_954_);
lean_dec_ref_known(v___x_952_, 1);
v_codes_955_ = lean_ctor_get(v_group_866_, 0);
lean_inc_ref(v_codes_955_);
v_tables_956_ = lean_ctor_get(v_group_866_, 1);
lean_inc_ref(v_tables_956_);
lean_dec_ref(v_group_866_);
v_fst_957_ = lean_ctor_get(v_a_954_, 0);
lean_inc(v_fst_957_);
v_snd_958_ = lean_ctor_get(v_a_954_, 1);
lean_inc(v_snd_958_);
lean_dec(v_a_954_);
v_dist_959_ = lean_ctor_get(v_codes_955_, 4);
lean_inc_ref(v_dist_959_);
lean_dec_ref(v_codes_955_);
v_dist_960_ = lean_ctor_get(v_tables_956_, 4);
lean_inc(v_dist_960_);
lean_dec_ref(v_tables_956_);
v___x_961_ = lean_unsigned_to_nat(40u);
v___x_962_ = lean_apply_4(v_read_863_, v___x_961_, v_dist_959_, v_dist_960_, v_snd_958_);
if (lean_obj_tag(v___x_962_) == 0)
{
lean_object* v_a_963_; lean_object* v___x_965_; uint8_t v_isShared_966_; uint8_t v_isSharedCheck_970_; 
lean_dec(v_fst_957_);
lean_dec_ref(v_next_873_);
lean_dec(v_pos_871_);
lean_dec_ref(v_cache_870_);
lean_dec_ref(v_pixels_869_);
v_a_963_ = lean_ctor_get(v___x_962_, 0);
v_isSharedCheck_970_ = !lean_is_exclusive(v___x_962_);
if (v_isSharedCheck_970_ == 0)
{
v___x_965_ = v___x_962_;
v_isShared_966_ = v_isSharedCheck_970_;
goto v_resetjp_964_;
}
else
{
lean_inc(v_a_963_);
lean_dec(v___x_962_);
v___x_965_ = lean_box(0);
v_isShared_966_ = v_isSharedCheck_970_;
goto v_resetjp_964_;
}
v_resetjp_964_:
{
lean_object* v___x_968_; 
if (v_isShared_966_ == 0)
{
v___x_968_ = v___x_965_;
goto v_reusejp_967_;
}
else
{
lean_object* v_reuseFailAlloc_969_; 
v_reuseFailAlloc_969_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_969_, 0, v_a_963_);
v___x_968_ = v_reuseFailAlloc_969_;
goto v_reusejp_967_;
}
v_reusejp_967_:
{
return v___x_968_;
}
}
}
else
{
lean_object* v_a_971_; lean_object* v_fst_972_; lean_object* v_snd_973_; lean_object* v___x_974_; 
v_a_971_ = lean_ctor_get(v___x_962_, 0);
lean_inc(v_a_971_);
lean_dec_ref_known(v___x_962_, 1);
v_fst_972_ = lean_ctor_get(v_a_971_, 0);
lean_inc(v_fst_972_);
v_snd_973_ = lean_ctor_get(v_a_971_, 1);
lean_inc(v_snd_973_);
lean_dec(v_a_971_);
v___x_974_ = lp_lean_x2dwebp_LeanWebP_Lz77_prefixValue___redArg(v_b_860_, v_fst_972_, v_snd_973_);
lean_dec(v_fst_972_);
if (lean_obj_tag(v___x_974_) == 0)
{
lean_object* v___x_975_; 
lean_dec_ref_known(v___x_974_, 1);
lean_dec(v_fst_957_);
lean_dec_ref(v_next_873_);
lean_dec(v_pos_871_);
lean_dec_ref(v_cache_870_);
lean_dec_ref(v_pixels_869_);
v___x_975_ = ((lean_object*)(lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__0));
return v___x_975_;
}
else
{
lean_object* v_a_976_; lean_object* v_fst_977_; lean_object* v_snd_978_; lean_object* v_dist_979_; uint8_t v___x_980_; 
v_a_976_ = lean_ctor_get(v___x_974_, 0);
lean_inc(v_a_976_);
lean_dec_ref_known(v___x_974_, 1);
v_fst_977_ = lean_ctor_get(v_a_976_, 0);
lean_inc(v_fst_977_);
v_snd_978_ = lean_ctor_get(v_a_976_, 1);
lean_inc(v_snd_978_);
lean_dec(v_a_976_);
v_dist_979_ = lp_lean_x2dwebp_LeanWebP_Lz77_planeCodeToDistance___redArg(v_width_865_, v_fst_977_);
lean_dec(v_fst_977_);
v___x_980_ = lean_nat_dec_le(v_dist_979_, v_pos_871_);
if (v___x_980_ == 0)
{
lean_object* v___x_981_; 
lean_dec(v_dist_979_);
lean_dec(v_snd_978_);
lean_dec(v_fst_957_);
lean_dec_ref(v_next_873_);
lean_dec(v_pos_871_);
lean_dec_ref(v_cache_870_);
lean_dec_ref(v_pixels_869_);
v___x_981_ = ((lean_object*)(lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__3));
return v___x_981_;
}
else
{
lean_object* v___x_982_; uint8_t v___x_983_; 
v___x_982_ = lean_nat_add(v_pos_871_, v_fst_957_);
v___x_983_ = lean_nat_dec_le(v___x_982_, v_n_861_);
if (v___x_983_ == 0)
{
lean_object* v___x_984_; 
lean_dec(v___x_982_);
lean_dec(v_dist_979_);
lean_dec(v_snd_978_);
lean_dec(v_fst_957_);
lean_dec_ref(v_next_873_);
lean_dec(v_pos_871_);
lean_dec_ref(v_cache_870_);
lean_dec_ref(v_pixels_869_);
v___x_984_ = ((lean_object*)(lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__6));
return v___x_984_;
}
else
{
lean_object* v_copied_985_; lean_object* v___x_986_; lean_object* v___x_987_; 
lean_inc(v_fst_957_);
lean_inc(v_pos_871_);
v_copied_985_ = lp_lean_x2dwebp_LeanWebP_WordCopy_copy___redArg(v_pixels_869_, v_pos_871_, v_dist_979_, v_fst_957_);
lean_dec(v_dist_979_);
v___x_986_ = lp_lean_x2dwebp_LeanWebP_Fast_RunSlots_insertRun___redArg(v_cs_862_, v_cache_870_, v_copied_985_, v_pos_871_, v_fst_957_);
v___x_987_ = lean_apply_5(v_next_873_, v_snd_978_, v_copied_985_, v___x_986_, v___x_982_, lean_box(0));
return v___x_987_;
}
}
}
}
}
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___boxed(lean_object* v_b_1045_, lean_object* v_n_1046_, lean_object* v_cs_1047_, lean_object* v_read_1048_, lean_object* v_first_1049_, lean_object* v_width_1050_, lean_object* v_group_1051_, lean_object* v_cur_1052_, lean_object* v_stage_1053_, lean_object* v_pixels_1054_, lean_object* v_cache_1055_, lean_object* v_pos_1056_, lean_object* v_hp_1057_, lean_object* v_next_1058_){
_start:
{
lean_object* v_res_1059_; 
v_res_1059_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith(v_b_1045_, v_n_1046_, v_cs_1047_, v_read_1048_, v_first_1049_, v_width_1050_, v_group_1051_, v_cur_1052_, v_stage_1053_, v_pixels_1054_, v_cache_1055_, v_pos_1056_, v_hp_1057_, v_next_1058_);
lean_dec(v_width_1050_);
lean_dec(v_cs_1047_);
lean_dec(v_n_1046_);
lean_dec_ref(v_b_1045_);
return v_res_1059_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_firstAt___redArg(lean_object* v_b_1060_, lean_object* v_base_1061_, uint64_t v_word_1062_, lean_object* v_off_1063_, lean_object* v_pc_1064_, lean_object* v_t_1065_){
_start:
{
lean_object* v___x_1066_; uint8_t v___x_1067_; 
v___x_1066_ = lean_unsigned_to_nat(40u);
v___x_1067_ = lean_nat_dec_le(v_off_1063_, v___x_1066_);
if (v___x_1067_ == 0)
{
lean_object* v___x_1068_; lean_object* v___x_1069_; 
v___x_1068_ = lp_lean_x2dwebp_LeanWebP_Lookup8_advance___redArg(v_base_1061_, v_off_1063_);
v___x_1069_ = lp_lean_x2dwebp_LeanWebP_WideSymbol_fresh___redArg(v_b_1060_, v_pc_1064_, v_t_1065_, v___x_1068_);
return v___x_1069_;
}
else
{
lean_object* v___x_1070_; 
v___x_1070_ = lp_lean_x2dwebp_LeanWebP_WideSymbol_resolve___redArg(v_pc_1064_, v_base_1061_, v_word_1062_, v_off_1063_);
return v___x_1070_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_firstAt___redArg___boxed(lean_object* v_b_1071_, lean_object* v_base_1072_, lean_object* v_word_1073_, lean_object* v_off_1074_, lean_object* v_pc_1075_, lean_object* v_t_1076_){
_start:
{
uint64_t v_word_boxed_1077_; lean_object* v_res_1078_; 
v_word_boxed_1077_ = lean_unbox_uint64(v_word_1073_);
lean_dec_ref(v_word_1073_);
v_res_1078_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_firstAt___redArg(v_b_1071_, v_base_1072_, v_word_boxed_1077_, v_off_1074_, v_pc_1075_, v_t_1076_);
lean_dec(v_t_1076_);
lean_dec(v_off_1074_);
lean_dec_ref(v_b_1071_);
return v_res_1078_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_firstAt(lean_object* v_b_1079_, lean_object* v_m_1080_, lean_object* v_base_1081_, lean_object* v_hr_1082_, uint64_t v_word_1083_, lean_object* v_off_1084_, lean_object* v_ho_1085_, lean_object* v_pc_1086_, lean_object* v_t_1087_){
_start:
{
lean_object* v___x_1088_; 
v___x_1088_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_firstAt___redArg(v_b_1079_, v_base_1081_, v_word_1083_, v_off_1084_, v_pc_1086_, v_t_1087_);
return v___x_1088_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_firstAt___boxed(lean_object* v_b_1089_, lean_object* v_m_1090_, lean_object* v_base_1091_, lean_object* v_hr_1092_, lean_object* v_word_1093_, lean_object* v_off_1094_, lean_object* v_ho_1095_, lean_object* v_pc_1096_, lean_object* v_t_1097_){
_start:
{
uint64_t v_word_boxed_1098_; lean_object* v_res_1099_; 
v_word_boxed_1098_ = lean_unbox_uint64(v_word_1093_);
lean_dec_ref(v_word_1093_);
v_res_1099_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_firstAt(v_b_1089_, v_m_1090_, v_base_1091_, v_hr_1092_, v_word_boxed_1098_, v_off_1094_, v_ho_1095_, v_pc_1096_, v_t_1097_);
lean_dec(v_t_1097_);
lean_dec(v_off_1094_);
lean_dec(v_m_1090_);
lean_dec_ref(v_b_1089_);
return v_res_1099_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__9_splitter___redArg(lean_object* v_x_1100_, lean_object* v_h__1_1101_, lean_object* v_h__2_1102_){
_start:
{
if (lean_obj_tag(v_x_1100_) == 0)
{
lean_object* v_a_1103_; lean_object* v___x_1104_; 
lean_dec(v_h__2_1102_);
v_a_1103_ = lean_ctor_get(v_x_1100_, 0);
lean_inc(v_a_1103_);
lean_dec_ref_known(v_x_1100_, 1);
v___x_1104_ = lean_apply_1(v_h__1_1101_, v_a_1103_);
return v___x_1104_;
}
else
{
lean_object* v_a_1105_; lean_object* v_fst_1106_; lean_object* v_snd_1107_; lean_object* v___x_1108_; 
lean_dec(v_h__1_1101_);
v_a_1105_ = lean_ctor_get(v_x_1100_, 0);
lean_inc(v_a_1105_);
lean_dec_ref_known(v_x_1100_, 1);
v_fst_1106_ = lean_ctor_get(v_a_1105_, 0);
lean_inc(v_fst_1106_);
v_snd_1107_ = lean_ctor_get(v_a_1105_, 1);
lean_inc(v_snd_1107_);
lean_dec(v_a_1105_);
v___x_1108_ = lean_apply_2(v_h__2_1102_, v_fst_1106_, v_snd_1107_);
return v___x_1108_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__9_splitter(lean_object* v_b_1109_, lean_object* v_cacheSize_1110_, lean_object* v_motive_1111_, lean_object* v_x_1112_, lean_object* v_h__1_1113_, lean_object* v_h__2_1114_){
_start:
{
if (lean_obj_tag(v_x_1112_) == 0)
{
lean_object* v_a_1115_; lean_object* v___x_1116_; 
lean_dec(v_h__2_1114_);
v_a_1115_ = lean_ctor_get(v_x_1112_, 0);
lean_inc(v_a_1115_);
lean_dec_ref_known(v_x_1112_, 1);
v___x_1116_ = lean_apply_1(v_h__1_1113_, v_a_1115_);
return v___x_1116_;
}
else
{
lean_object* v_a_1117_; lean_object* v_fst_1118_; lean_object* v_snd_1119_; lean_object* v___x_1120_; 
lean_dec(v_h__1_1113_);
v_a_1117_ = lean_ctor_get(v_x_1112_, 0);
lean_inc(v_a_1117_);
lean_dec_ref_known(v_x_1112_, 1);
v_fst_1118_ = lean_ctor_get(v_a_1117_, 0);
lean_inc(v_fst_1118_);
v_snd_1119_ = lean_ctor_get(v_a_1117_, 1);
lean_inc(v_snd_1119_);
lean_dec(v_a_1117_);
v___x_1120_ = lean_apply_2(v_h__2_1114_, v_fst_1118_, v_snd_1119_);
return v___x_1120_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__9_splitter___boxed(lean_object* v_b_1121_, lean_object* v_cacheSize_1122_, lean_object* v_motive_1123_, lean_object* v_x_1124_, lean_object* v_h__1_1125_, lean_object* v_h__2_1126_){
_start:
{
lean_object* v_res_1127_; 
v_res_1127_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__9_splitter(v_b_1121_, v_cacheSize_1122_, v_motive_1123_, v_x_1124_, v_h__1_1125_, v_h__2_1126_);
lean_dec(v_cacheSize_1122_);
lean_dec_ref(v_b_1121_);
return v_res_1127_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__7_splitter___redArg(lean_object* v_x_1128_, lean_object* v_h__1_1129_, lean_object* v_h__2_1130_, lean_object* v_h__3_1131_){
_start:
{
switch(lean_obj_tag(v_x_1128_))
{
case 0:
{
uint32_t v_green_1132_; lean_object* v___x_1133_; lean_object* v___x_1134_; 
lean_dec(v_h__3_1131_);
lean_dec(v_h__2_1130_);
v_green_1132_ = lean_ctor_get_uint32(v_x_1128_, 0);
lean_dec_ref_known(v_x_1128_, 0);
v___x_1133_ = lean_box_uint32(v_green_1132_);
v___x_1134_ = lean_apply_1(v_h__1_1129_, v___x_1133_);
return v___x_1134_;
}
case 1:
{
lean_object* v_sym_1135_; lean_object* v___x_1136_; 
lean_dec(v_h__2_1130_);
lean_dec(v_h__1_1129_);
v_sym_1135_ = lean_ctor_get(v_x_1128_, 0);
lean_inc(v_sym_1135_);
lean_dec_ref_known(v_x_1128_, 1);
v___x_1136_ = lean_apply_2(v_h__3_1131_, v_sym_1135_, lean_box(0));
return v___x_1136_;
}
default: 
{
lean_object* v_key_1137_; lean_object* v___x_1138_; 
lean_dec(v_h__3_1131_);
lean_dec(v_h__1_1129_);
v_key_1137_ = lean_ctor_get(v_x_1128_, 0);
lean_inc(v_key_1137_);
lean_dec_ref_known(v_x_1128_, 1);
v___x_1138_ = lean_apply_2(v_h__2_1130_, v_key_1137_, lean_box(0));
return v___x_1138_;
}
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__7_splitter(lean_object* v_cacheSize_1139_, lean_object* v_motive_1140_, lean_object* v_x_1141_, lean_object* v_h__1_1142_, lean_object* v_h__2_1143_, lean_object* v_h__3_1144_){
_start:
{
switch(lean_obj_tag(v_x_1141_))
{
case 0:
{
uint32_t v_green_1145_; lean_object* v___x_1146_; lean_object* v___x_1147_; 
lean_dec(v_h__3_1144_);
lean_dec(v_h__2_1143_);
v_green_1145_ = lean_ctor_get_uint32(v_x_1141_, 0);
lean_dec_ref_known(v_x_1141_, 0);
v___x_1146_ = lean_box_uint32(v_green_1145_);
v___x_1147_ = lean_apply_1(v_h__1_1142_, v___x_1146_);
return v___x_1147_;
}
case 1:
{
lean_object* v_sym_1148_; lean_object* v___x_1149_; 
lean_dec(v_h__2_1143_);
lean_dec(v_h__1_1142_);
v_sym_1148_ = lean_ctor_get(v_x_1141_, 0);
lean_inc(v_sym_1148_);
lean_dec_ref_known(v_x_1141_, 1);
v___x_1149_ = lean_apply_2(v_h__3_1144_, v_sym_1148_, lean_box(0));
return v___x_1149_;
}
default: 
{
lean_object* v_key_1150_; lean_object* v___x_1151_; 
lean_dec(v_h__3_1144_);
lean_dec(v_h__1_1142_);
v_key_1150_ = lean_ctor_get(v_x_1141_, 0);
lean_inc(v_key_1150_);
lean_dec_ref_known(v_x_1141_, 1);
v___x_1151_ = lean_apply_2(v_h__2_1143_, v_key_1150_, lean_box(0));
return v___x_1151_;
}
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__7_splitter___boxed(lean_object* v_cacheSize_1152_, lean_object* v_motive_1153_, lean_object* v_x_1154_, lean_object* v_h__1_1155_, lean_object* v_h__2_1156_, lean_object* v_h__3_1157_){
_start:
{
lean_object* v_res_1158_; 
v_res_1158_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__7_splitter(v_cacheSize_1152_, v_motive_1153_, v_x_1154_, v_h__1_1155_, v_h__2_1156_, v_h__3_1157_);
lean_dec(v_cacheSize_1152_);
return v_res_1158_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__1_splitter___redArg(lean_object* v_x_1159_, lean_object* v_h__1_1160_, lean_object* v_h__2_1161_){
_start:
{
if (lean_obj_tag(v_x_1159_) == 0)
{
lean_object* v_a_1162_; lean_object* v___x_1163_; 
lean_dec(v_h__2_1161_);
v_a_1162_ = lean_ctor_get(v_x_1159_, 0);
lean_inc(v_a_1162_);
lean_dec_ref_known(v_x_1159_, 1);
v___x_1163_ = lean_apply_1(v_h__1_1160_, v_a_1162_);
return v___x_1163_;
}
else
{
lean_object* v_a_1164_; lean_object* v_fst_1165_; lean_object* v_snd_1166_; lean_object* v___x_1167_; 
lean_dec(v_h__1_1160_);
v_a_1164_ = lean_ctor_get(v_x_1159_, 0);
lean_inc(v_a_1164_);
lean_dec_ref_known(v_x_1159_, 1);
v_fst_1165_ = lean_ctor_get(v_a_1164_, 0);
lean_inc(v_fst_1165_);
v_snd_1166_ = lean_ctor_get(v_a_1164_, 1);
lean_inc(v_snd_1166_);
lean_dec(v_a_1164_);
v___x_1167_ = lean_apply_2(v_h__2_1161_, v_fst_1165_, v_snd_1166_);
return v___x_1167_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__1_splitter(lean_object* v_b_1168_, lean_object* v_motive_1169_, lean_object* v_x_1170_, lean_object* v_h__1_1171_, lean_object* v_h__2_1172_){
_start:
{
if (lean_obj_tag(v_x_1170_) == 0)
{
lean_object* v_a_1173_; lean_object* v___x_1174_; 
lean_dec(v_h__2_1172_);
v_a_1173_ = lean_ctor_get(v_x_1170_, 0);
lean_inc(v_a_1173_);
lean_dec_ref_known(v_x_1170_, 1);
v___x_1174_ = lean_apply_1(v_h__1_1171_, v_a_1173_);
return v___x_1174_;
}
else
{
lean_object* v_a_1175_; lean_object* v_fst_1176_; lean_object* v_snd_1177_; lean_object* v___x_1178_; 
lean_dec(v_h__1_1171_);
v_a_1175_ = lean_ctor_get(v_x_1170_, 0);
lean_inc(v_a_1175_);
lean_dec_ref_known(v_x_1170_, 1);
v_fst_1176_ = lean_ctor_get(v_a_1175_, 0);
lean_inc(v_fst_1176_);
v_snd_1177_ = lean_ctor_get(v_a_1175_, 1);
lean_inc(v_snd_1177_);
lean_dec(v_a_1175_);
v___x_1178_ = lean_apply_2(v_h__2_1172_, v_fst_1176_, v_snd_1177_);
return v___x_1178_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__1_splitter___boxed(lean_object* v_b_1179_, lean_object* v_motive_1180_, lean_object* v_x_1181_, lean_object* v_h__1_1182_, lean_object* v_h__2_1183_){
_start:
{
lean_object* v_res_1184_; 
v_res_1184_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__1_splitter(v_b_1179_, v_motive_1180_, v_x_1181_, v_h__1_1182_, v_h__2_1183_);
lean_dec_ref(v_b_1179_);
return v_res_1184_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__3_splitter___redArg(lean_object* v_x_1185_, lean_object* v_h__1_1186_, lean_object* v_h__2_1187_){
_start:
{
if (lean_obj_tag(v_x_1185_) == 0)
{
lean_object* v_a_1188_; lean_object* v___x_1189_; 
lean_dec(v_h__2_1187_);
v_a_1188_ = lean_ctor_get(v_x_1185_, 0);
lean_inc(v_a_1188_);
lean_dec_ref_known(v_x_1185_, 1);
v___x_1189_ = lean_apply_1(v_h__1_1186_, v_a_1188_);
return v___x_1189_;
}
else
{
lean_object* v_a_1190_; lean_object* v_fst_1191_; lean_object* v_snd_1192_; lean_object* v___x_1193_; 
lean_dec(v_h__1_1186_);
v_a_1190_ = lean_ctor_get(v_x_1185_, 0);
lean_inc(v_a_1190_);
lean_dec_ref_known(v_x_1185_, 1);
v_fst_1191_ = lean_ctor_get(v_a_1190_, 0);
lean_inc(v_fst_1191_);
v_snd_1192_ = lean_ctor_get(v_a_1190_, 1);
lean_inc(v_snd_1192_);
lean_dec(v_a_1190_);
v___x_1193_ = lean_apply_2(v_h__2_1187_, v_fst_1191_, v_snd_1192_);
return v___x_1193_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__3_splitter(lean_object* v_b_1194_, lean_object* v_motive_1195_, lean_object* v_x_1196_, lean_object* v_h__1_1197_, lean_object* v_h__2_1198_){
_start:
{
if (lean_obj_tag(v_x_1196_) == 0)
{
lean_object* v_a_1199_; lean_object* v___x_1200_; 
lean_dec(v_h__2_1198_);
v_a_1199_ = lean_ctor_get(v_x_1196_, 0);
lean_inc(v_a_1199_);
lean_dec_ref_known(v_x_1196_, 1);
v___x_1200_ = lean_apply_1(v_h__1_1197_, v_a_1199_);
return v___x_1200_;
}
else
{
lean_object* v_a_1201_; lean_object* v_fst_1202_; lean_object* v_snd_1203_; lean_object* v___x_1204_; 
lean_dec(v_h__1_1197_);
v_a_1201_ = lean_ctor_get(v_x_1196_, 0);
lean_inc(v_a_1201_);
lean_dec_ref_known(v_x_1196_, 1);
v_fst_1202_ = lean_ctor_get(v_a_1201_, 0);
lean_inc(v_fst_1202_);
v_snd_1203_ = lean_ctor_get(v_a_1201_, 1);
lean_inc(v_snd_1203_);
lean_dec(v_a_1201_);
v___x_1204_ = lean_apply_2(v_h__2_1198_, v_fst_1202_, v_snd_1203_);
return v___x_1204_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__3_splitter___boxed(lean_object* v_b_1205_, lean_object* v_motive_1206_, lean_object* v_x_1207_, lean_object* v_h__1_1208_, lean_object* v_h__2_1209_){
_start:
{
lean_object* v_res_1210_; 
v_res_1210_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__3_splitter(v_b_1205_, v_motive_1206_, v_x_1207_, v_h__1_1208_, v_h__2_1209_);
lean_dec_ref(v_b_1205_);
return v_res_1210_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__5_splitter___redArg(lean_object* v_x_1211_, lean_object* v_h__1_1212_, lean_object* v_h__2_1213_){
_start:
{
if (lean_obj_tag(v_x_1211_) == 0)
{
lean_object* v_a_1214_; lean_object* v___x_1215_; 
lean_dec(v_h__2_1213_);
v_a_1214_ = lean_ctor_get(v_x_1211_, 0);
lean_inc(v_a_1214_);
lean_dec_ref_known(v_x_1211_, 1);
v___x_1215_ = lean_apply_1(v_h__1_1212_, v_a_1214_);
return v___x_1215_;
}
else
{
lean_object* v_a_1216_; lean_object* v_fst_1217_; lean_object* v_snd_1218_; lean_object* v___x_1219_; 
lean_dec(v_h__1_1212_);
v_a_1216_ = lean_ctor_get(v_x_1211_, 0);
lean_inc(v_a_1216_);
lean_dec_ref_known(v_x_1211_, 1);
v_fst_1217_ = lean_ctor_get(v_a_1216_, 0);
lean_inc(v_fst_1217_);
v_snd_1218_ = lean_ctor_get(v_a_1216_, 1);
lean_inc(v_snd_1218_);
lean_dec(v_a_1216_);
v___x_1219_ = lean_apply_2(v_h__2_1213_, v_fst_1217_, v_snd_1218_);
return v___x_1219_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__5_splitter(lean_object* v_b_1220_, lean_object* v_motive_1221_, lean_object* v_x_1222_, lean_object* v_h__1_1223_, lean_object* v_h__2_1224_){
_start:
{
if (lean_obj_tag(v_x_1222_) == 0)
{
lean_object* v_a_1225_; lean_object* v___x_1226_; 
lean_dec(v_h__2_1224_);
v_a_1225_ = lean_ctor_get(v_x_1222_, 0);
lean_inc(v_a_1225_);
lean_dec_ref_known(v_x_1222_, 1);
v___x_1226_ = lean_apply_1(v_h__1_1223_, v_a_1225_);
return v___x_1226_;
}
else
{
lean_object* v_a_1227_; lean_object* v_fst_1228_; lean_object* v_snd_1229_; lean_object* v___x_1230_; 
lean_dec(v_h__1_1223_);
v_a_1227_ = lean_ctor_get(v_x_1222_, 0);
lean_inc(v_a_1227_);
lean_dec_ref_known(v_x_1222_, 1);
v_fst_1228_ = lean_ctor_get(v_a_1227_, 0);
lean_inc(v_fst_1228_);
v_snd_1229_ = lean_ctor_get(v_a_1227_, 1);
lean_inc(v_snd_1229_);
lean_dec(v_a_1227_);
v___x_1230_ = lean_apply_2(v_h__2_1224_, v_fst_1228_, v_snd_1229_);
return v___x_1230_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__5_splitter___boxed(lean_object* v_b_1231_, lean_object* v_motive_1232_, lean_object* v_x_1233_, lean_object* v_h__1_1234_, lean_object* v_h__2_1235_){
_start:
{
lean_object* v_res_1236_; 
v_res_1236_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_loop_match__5_splitter(v_b_1231_, v_motive_1232_, v_x_1233_, v_h__1_1234_, v_h__2_1235_);
lean_dec_ref(v_b_1231_);
return v_res_1236_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__9_splitter___redArg(lean_object* v_x_1237_, lean_object* v_h__1_1238_, lean_object* v_h__2_1239_){
_start:
{
if (lean_obj_tag(v_x_1237_) == 0)
{
lean_object* v_a_1240_; lean_object* v___x_1241_; 
lean_dec(v_h__2_1239_);
v_a_1240_ = lean_ctor_get(v_x_1237_, 0);
lean_inc(v_a_1240_);
lean_dec_ref_known(v_x_1237_, 1);
v___x_1241_ = lean_apply_1(v_h__1_1238_, v_a_1240_);
return v___x_1241_;
}
else
{
lean_object* v_a_1242_; lean_object* v_fst_1243_; lean_object* v_snd_1244_; lean_object* v___x_1245_; 
lean_dec(v_h__1_1238_);
v_a_1242_ = lean_ctor_get(v_x_1237_, 0);
lean_inc(v_a_1242_);
lean_dec_ref_known(v_x_1237_, 1);
v_fst_1243_ = lean_ctor_get(v_a_1242_, 0);
lean_inc(v_fst_1243_);
v_snd_1244_ = lean_ctor_get(v_a_1242_, 1);
lean_inc(v_snd_1244_);
lean_dec(v_a_1242_);
v___x_1245_ = lean_apply_2(v_h__2_1239_, v_fst_1243_, v_snd_1244_);
return v___x_1245_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__9_splitter(lean_object* v_b_1246_, lean_object* v_cs_1247_, lean_object* v_motive_1248_, lean_object* v_x_1249_, lean_object* v_h__1_1250_, lean_object* v_h__2_1251_){
_start:
{
if (lean_obj_tag(v_x_1249_) == 0)
{
lean_object* v_a_1252_; lean_object* v___x_1253_; 
lean_dec(v_h__2_1251_);
v_a_1252_ = lean_ctor_get(v_x_1249_, 0);
lean_inc(v_a_1252_);
lean_dec_ref_known(v_x_1249_, 1);
v___x_1253_ = lean_apply_1(v_h__1_1250_, v_a_1252_);
return v___x_1253_;
}
else
{
lean_object* v_a_1254_; lean_object* v_fst_1255_; lean_object* v_snd_1256_; lean_object* v___x_1257_; 
lean_dec(v_h__1_1250_);
v_a_1254_ = lean_ctor_get(v_x_1249_, 0);
lean_inc(v_a_1254_);
lean_dec_ref_known(v_x_1249_, 1);
v_fst_1255_ = lean_ctor_get(v_a_1254_, 0);
lean_inc(v_fst_1255_);
v_snd_1256_ = lean_ctor_get(v_a_1254_, 1);
lean_inc(v_snd_1256_);
lean_dec(v_a_1254_);
v___x_1257_ = lean_apply_2(v_h__2_1251_, v_fst_1255_, v_snd_1256_);
return v___x_1257_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__9_splitter___boxed(lean_object* v_b_1258_, lean_object* v_cs_1259_, lean_object* v_motive_1260_, lean_object* v_x_1261_, lean_object* v_h__1_1262_, lean_object* v_h__2_1263_){
_start:
{
lean_object* v_res_1264_; 
v_res_1264_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__9_splitter(v_b_1258_, v_cs_1259_, v_motive_1260_, v_x_1261_, v_h__1_1262_, v_h__2_1263_);
lean_dec(v_cs_1259_);
lean_dec_ref(v_b_1258_);
return v_res_1264_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__7_splitter___redArg(lean_object* v_x_1265_, lean_object* v_h__1_1266_, lean_object* v_h__2_1267_, lean_object* v_h__3_1268_){
_start:
{
switch(lean_obj_tag(v_x_1265_))
{
case 0:
{
uint32_t v_green_1269_; lean_object* v___x_1270_; lean_object* v___x_1271_; 
lean_dec(v_h__3_1268_);
lean_dec(v_h__2_1267_);
v_green_1269_ = lean_ctor_get_uint32(v_x_1265_, 0);
lean_dec_ref_known(v_x_1265_, 0);
v___x_1270_ = lean_box_uint32(v_green_1269_);
v___x_1271_ = lean_apply_1(v_h__1_1266_, v___x_1270_);
return v___x_1271_;
}
case 1:
{
lean_object* v_sym_1272_; lean_object* v___x_1273_; 
lean_dec(v_h__2_1267_);
lean_dec(v_h__1_1266_);
v_sym_1272_ = lean_ctor_get(v_x_1265_, 0);
lean_inc(v_sym_1272_);
lean_dec_ref_known(v_x_1265_, 1);
v___x_1273_ = lean_apply_2(v_h__3_1268_, v_sym_1272_, lean_box(0));
return v___x_1273_;
}
default: 
{
lean_object* v_key_1274_; lean_object* v___x_1275_; 
lean_dec(v_h__3_1268_);
lean_dec(v_h__1_1266_);
v_key_1274_ = lean_ctor_get(v_x_1265_, 0);
lean_inc(v_key_1274_);
lean_dec_ref_known(v_x_1265_, 1);
v___x_1275_ = lean_apply_2(v_h__2_1267_, v_key_1274_, lean_box(0));
return v___x_1275_;
}
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__7_splitter(lean_object* v_cs_1276_, lean_object* v_motive_1277_, lean_object* v_x_1278_, lean_object* v_h__1_1279_, lean_object* v_h__2_1280_, lean_object* v_h__3_1281_){
_start:
{
switch(lean_obj_tag(v_x_1278_))
{
case 0:
{
uint32_t v_green_1282_; lean_object* v___x_1283_; lean_object* v___x_1284_; 
lean_dec(v_h__3_1281_);
lean_dec(v_h__2_1280_);
v_green_1282_ = lean_ctor_get_uint32(v_x_1278_, 0);
lean_dec_ref_known(v_x_1278_, 0);
v___x_1283_ = lean_box_uint32(v_green_1282_);
v___x_1284_ = lean_apply_1(v_h__1_1279_, v___x_1283_);
return v___x_1284_;
}
case 1:
{
lean_object* v_sym_1285_; lean_object* v___x_1286_; 
lean_dec(v_h__2_1280_);
lean_dec(v_h__1_1279_);
v_sym_1285_ = lean_ctor_get(v_x_1278_, 0);
lean_inc(v_sym_1285_);
lean_dec_ref_known(v_x_1278_, 1);
v___x_1286_ = lean_apply_2(v_h__3_1281_, v_sym_1285_, lean_box(0));
return v___x_1286_;
}
default: 
{
lean_object* v_key_1287_; lean_object* v___x_1288_; 
lean_dec(v_h__3_1281_);
lean_dec(v_h__1_1279_);
v_key_1287_ = lean_ctor_get(v_x_1278_, 0);
lean_inc(v_key_1287_);
lean_dec_ref_known(v_x_1278_, 1);
v___x_1288_ = lean_apply_2(v_h__2_1280_, v_key_1287_, lean_box(0));
return v___x_1288_;
}
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__7_splitter___boxed(lean_object* v_cs_1289_, lean_object* v_motive_1290_, lean_object* v_x_1291_, lean_object* v_h__1_1292_, lean_object* v_h__2_1293_, lean_object* v_h__3_1294_){
_start:
{
lean_object* v_res_1295_; 
v_res_1295_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__7_splitter(v_cs_1289_, v_motive_1290_, v_x_1291_, v_h__1_1292_, v_h__2_1293_, v_h__3_1294_);
lean_dec(v_cs_1289_);
return v_res_1295_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__1_splitter___redArg(lean_object* v_result_1296_, lean_object* v_h__1_1297_, lean_object* v_h__2_1298_){
_start:
{
if (lean_obj_tag(v_result_1296_) == 0)
{
lean_object* v_a_1299_; lean_object* v___x_1300_; 
lean_dec(v_h__2_1298_);
v_a_1299_ = lean_ctor_get(v_result_1296_, 0);
lean_inc(v_a_1299_);
lean_dec_ref_known(v_result_1296_, 1);
v___x_1300_ = lean_apply_1(v_h__1_1297_, v_a_1299_);
return v___x_1300_;
}
else
{
lean_object* v_a_1301_; lean_object* v_fst_1302_; lean_object* v_snd_1303_; lean_object* v___x_1304_; 
lean_dec(v_h__1_1297_);
v_a_1301_ = lean_ctor_get(v_result_1296_, 0);
lean_inc(v_a_1301_);
lean_dec_ref_known(v_result_1296_, 1);
v_fst_1302_ = lean_ctor_get(v_a_1301_, 0);
lean_inc(v_fst_1302_);
v_snd_1303_ = lean_ctor_get(v_a_1301_, 1);
lean_inc(v_snd_1303_);
lean_dec(v_a_1301_);
v___x_1304_ = lean_apply_2(v_h__2_1298_, v_fst_1302_, v_snd_1303_);
return v___x_1304_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__1_splitter(lean_object* v_b_1305_, lean_object* v_motive_1306_, lean_object* v_result_1307_, lean_object* v_h__1_1308_, lean_object* v_h__2_1309_){
_start:
{
if (lean_obj_tag(v_result_1307_) == 0)
{
lean_object* v_a_1310_; lean_object* v___x_1311_; 
lean_dec(v_h__2_1309_);
v_a_1310_ = lean_ctor_get(v_result_1307_, 0);
lean_inc(v_a_1310_);
lean_dec_ref_known(v_result_1307_, 1);
v___x_1311_ = lean_apply_1(v_h__1_1308_, v_a_1310_);
return v___x_1311_;
}
else
{
lean_object* v_a_1312_; lean_object* v_fst_1313_; lean_object* v_snd_1314_; lean_object* v___x_1315_; 
lean_dec(v_h__1_1308_);
v_a_1312_ = lean_ctor_get(v_result_1307_, 0);
lean_inc(v_a_1312_);
lean_dec_ref_known(v_result_1307_, 1);
v_fst_1313_ = lean_ctor_get(v_a_1312_, 0);
lean_inc(v_fst_1313_);
v_snd_1314_ = lean_ctor_get(v_a_1312_, 1);
lean_inc(v_snd_1314_);
lean_dec(v_a_1312_);
v___x_1315_ = lean_apply_2(v_h__2_1309_, v_fst_1313_, v_snd_1314_);
return v___x_1315_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__1_splitter___boxed(lean_object* v_b_1316_, lean_object* v_motive_1317_, lean_object* v_result_1318_, lean_object* v_h__1_1319_, lean_object* v_h__2_1320_){
_start:
{
lean_object* v_res_1321_; 
v_res_1321_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__1_splitter(v_b_1316_, v_motive_1317_, v_result_1318_, v_h__1_1319_, v_h__2_1320_);
lean_dec_ref(v_b_1316_);
return v_res_1321_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__3_splitter___redArg(lean_object* v_x_1322_, lean_object* v_h__1_1323_, lean_object* v_h__2_1324_){
_start:
{
if (lean_obj_tag(v_x_1322_) == 0)
{
lean_object* v_a_1325_; lean_object* v___x_1326_; 
lean_dec(v_h__2_1324_);
v_a_1325_ = lean_ctor_get(v_x_1322_, 0);
lean_inc(v_a_1325_);
lean_dec_ref_known(v_x_1322_, 1);
v___x_1326_ = lean_apply_1(v_h__1_1323_, v_a_1325_);
return v___x_1326_;
}
else
{
lean_object* v_a_1327_; lean_object* v_fst_1328_; lean_object* v_snd_1329_; lean_object* v___x_1330_; 
lean_dec(v_h__1_1323_);
v_a_1327_ = lean_ctor_get(v_x_1322_, 0);
lean_inc(v_a_1327_);
lean_dec_ref_known(v_x_1322_, 1);
v_fst_1328_ = lean_ctor_get(v_a_1327_, 0);
lean_inc(v_fst_1328_);
v_snd_1329_ = lean_ctor_get(v_a_1327_, 1);
lean_inc(v_snd_1329_);
lean_dec(v_a_1327_);
v___x_1330_ = lean_apply_2(v_h__2_1324_, v_fst_1328_, v_snd_1329_);
return v___x_1330_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__3_splitter(lean_object* v_b_1331_, lean_object* v_motive_1332_, lean_object* v_x_1333_, lean_object* v_h__1_1334_, lean_object* v_h__2_1335_){
_start:
{
if (lean_obj_tag(v_x_1333_) == 0)
{
lean_object* v_a_1336_; lean_object* v___x_1337_; 
lean_dec(v_h__2_1335_);
v_a_1336_ = lean_ctor_get(v_x_1333_, 0);
lean_inc(v_a_1336_);
lean_dec_ref_known(v_x_1333_, 1);
v___x_1337_ = lean_apply_1(v_h__1_1334_, v_a_1336_);
return v___x_1337_;
}
else
{
lean_object* v_a_1338_; lean_object* v_fst_1339_; lean_object* v_snd_1340_; lean_object* v___x_1341_; 
lean_dec(v_h__1_1334_);
v_a_1338_ = lean_ctor_get(v_x_1333_, 0);
lean_inc(v_a_1338_);
lean_dec_ref_known(v_x_1333_, 1);
v_fst_1339_ = lean_ctor_get(v_a_1338_, 0);
lean_inc(v_fst_1339_);
v_snd_1340_ = lean_ctor_get(v_a_1338_, 1);
lean_inc(v_snd_1340_);
lean_dec(v_a_1338_);
v___x_1341_ = lean_apply_2(v_h__2_1335_, v_fst_1339_, v_snd_1340_);
return v___x_1341_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__3_splitter___boxed(lean_object* v_b_1342_, lean_object* v_motive_1343_, lean_object* v_x_1344_, lean_object* v_h__1_1345_, lean_object* v_h__2_1346_){
_start:
{
lean_object* v_res_1347_; 
v_res_1347_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__3_splitter(v_b_1342_, v_motive_1343_, v_x_1344_, v_h__1_1345_, v_h__2_1346_);
lean_dec_ref(v_b_1342_);
return v_res_1347_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__5_splitter___redArg(lean_object* v_x_1348_, lean_object* v_h__1_1349_, lean_object* v_h__2_1350_){
_start:
{
if (lean_obj_tag(v_x_1348_) == 0)
{
lean_object* v_a_1351_; lean_object* v___x_1352_; 
lean_dec(v_h__2_1350_);
v_a_1351_ = lean_ctor_get(v_x_1348_, 0);
lean_inc(v_a_1351_);
lean_dec_ref_known(v_x_1348_, 1);
v___x_1352_ = lean_apply_1(v_h__1_1349_, v_a_1351_);
return v___x_1352_;
}
else
{
lean_object* v_a_1353_; lean_object* v_fst_1354_; lean_object* v_snd_1355_; lean_object* v___x_1356_; 
lean_dec(v_h__1_1349_);
v_a_1353_ = lean_ctor_get(v_x_1348_, 0);
lean_inc(v_a_1353_);
lean_dec_ref_known(v_x_1348_, 1);
v_fst_1354_ = lean_ctor_get(v_a_1353_, 0);
lean_inc(v_fst_1354_);
v_snd_1355_ = lean_ctor_get(v_a_1353_, 1);
lean_inc(v_snd_1355_);
lean_dec(v_a_1353_);
v___x_1356_ = lean_apply_2(v_h__2_1350_, v_fst_1354_, v_snd_1355_);
return v___x_1356_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__5_splitter(lean_object* v_b_1357_, lean_object* v_motive_1358_, lean_object* v_x_1359_, lean_object* v_h__1_1360_, lean_object* v_h__2_1361_){
_start:
{
if (lean_obj_tag(v_x_1359_) == 0)
{
lean_object* v_a_1362_; lean_object* v___x_1363_; 
lean_dec(v_h__2_1361_);
v_a_1362_ = lean_ctor_get(v_x_1359_, 0);
lean_inc(v_a_1362_);
lean_dec_ref_known(v_x_1359_, 1);
v___x_1363_ = lean_apply_1(v_h__1_1360_, v_a_1362_);
return v___x_1363_;
}
else
{
lean_object* v_a_1364_; lean_object* v_fst_1365_; lean_object* v_snd_1366_; lean_object* v___x_1367_; 
lean_dec(v_h__1_1360_);
v_a_1364_ = lean_ctor_get(v_x_1359_, 0);
lean_inc(v_a_1364_);
lean_dec_ref_known(v_x_1359_, 1);
v_fst_1365_ = lean_ctor_get(v_a_1364_, 0);
lean_inc(v_fst_1365_);
v_snd_1366_ = lean_ctor_get(v_a_1364_, 1);
lean_inc(v_snd_1366_);
lean_dec(v_a_1364_);
v___x_1367_ = lean_apply_2(v_h__2_1361_, v_fst_1365_, v_snd_1366_);
return v___x_1367_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__5_splitter___boxed(lean_object* v_b_1368_, lean_object* v_motive_1369_, lean_object* v_x_1370_, lean_object* v_h__1_1371_, lean_object* v_h__2_1372_){
_start:
{
lean_object* v_res_1373_; 
v_res_1373_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith_match__5_splitter(v_b_1368_, v_motive_1369_, v_x_1370_, v_h__1_1371_, v_h__2_1372_);
lean_dec_ref(v_b_1368_);
return v_res_1373_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_spanStop(lean_object* v_n_1374_, lean_object* v_width_1375_, lean_object* v_precision_1376_, lean_object* v_pos_1377_){
_start:
{
lean_object* v___x_1378_; uint8_t v___x_1379_; 
v___x_1378_ = lean_unsigned_to_nat(16u);
v___x_1379_ = lean_nat_dec_le(v_precision_1376_, v___x_1378_);
if (v___x_1379_ == 0)
{
lean_dec(v_width_1375_);
lean_inc(v_pos_1377_);
return v_pos_1377_;
}
else
{
lean_object* v_x_1380_; lean_object* v___y_1382_; lean_object* v___x_1386_; lean_object* v___x_1387_; lean_object* v___x_1388_; lean_object* v___x_1389_; uint8_t v___x_1390_; 
v_x_1380_ = lean_nat_mod(v_pos_1377_, v_width_1375_);
v___x_1386_ = lean_nat_shiftr(v_x_1380_, v_precision_1376_);
v___x_1387_ = lean_unsigned_to_nat(1u);
v___x_1388_ = lean_nat_add(v___x_1386_, v___x_1387_);
lean_dec(v___x_1386_);
v___x_1389_ = lean_nat_shiftl(v___x_1388_, v_precision_1376_);
lean_dec(v___x_1388_);
v___x_1390_ = lean_nat_dec_le(v_width_1375_, v___x_1389_);
if (v___x_1390_ == 0)
{
lean_dec(v_width_1375_);
v___y_1382_ = v___x_1389_;
goto v___jp_1381_;
}
else
{
lean_dec(v___x_1389_);
v___y_1382_ = v_width_1375_;
goto v___jp_1381_;
}
v___jp_1381_:
{
lean_object* v___x_1383_; lean_object* v___x_1384_; uint8_t v___x_1385_; 
v___x_1383_ = lean_nat_sub(v___y_1382_, v_x_1380_);
lean_dec(v_x_1380_);
lean_dec(v___y_1382_);
v___x_1384_ = lean_nat_add(v_pos_1377_, v___x_1383_);
lean_dec(v___x_1383_);
v___x_1385_ = lean_nat_dec_le(v_n_1374_, v___x_1384_);
if (v___x_1385_ == 0)
{
return v___x_1384_;
}
else
{
lean_dec(v___x_1384_);
lean_inc(v_n_1374_);
return v_n_1374_;
}
}
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_spanStop___boxed(lean_object* v_n_1391_, lean_object* v_width_1392_, lean_object* v_precision_1393_, lean_object* v_pos_1394_){
_start:
{
lean_object* v_res_1395_; 
v_res_1395_ = lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_spanStop(v_n_1391_, v_width_1392_, v_precision_1393_, v_pos_1394_);
lean_dec(v_pos_1394_);
lean_dec(v_precision_1393_);
lean_dec(v_n_1391_);
return v_res_1395_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_tileSide(lean_object* v_precision_1396_){
_start:
{
lean_object* v___x_1397_; uint8_t v___x_1398_; 
v___x_1397_ = lean_unsigned_to_nat(16u);
v___x_1398_ = lean_nat_dec_le(v_precision_1396_, v___x_1397_);
if (v___x_1398_ == 0)
{
lean_object* v___x_1399_; 
v___x_1399_ = lean_unsigned_to_nat(0u);
return v___x_1399_;
}
else
{
lean_object* v___x_1400_; lean_object* v___x_1401_; 
v___x_1400_ = lean_unsigned_to_nat(2u);
v___x_1401_ = lean_nat_pow(v___x_1400_, v_precision_1396_);
return v___x_1401_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_tileSide___boxed(lean_object* v_precision_1402_){
_start:
{
lean_object* v_res_1403_; 
v_res_1403_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_tileSide(v_precision_1402_);
lean_dec(v_precision_1402_);
return v_res_1403_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_spanWithSide(lean_object* v_n_1404_, lean_object* v_width_1405_, lean_object* v_precision_1406_, lean_object* v_pos_1407_, lean_object* v_side_1408_){
_start:
{
lean_object* v___x_1409_; uint8_t v___x_1410_; 
v___x_1409_ = lean_unsigned_to_nat(0u);
v___x_1410_ = lean_nat_dec_eq(v_side_1408_, v___x_1409_);
if (v___x_1410_ == 0)
{
lean_object* v_x_1411_; lean_object* v___y_1413_; lean_object* v___x_1417_; lean_object* v___x_1418_; lean_object* v___x_1419_; lean_object* v___x_1420_; uint8_t v___x_1421_; 
v_x_1411_ = lean_nat_mod(v_pos_1407_, v_width_1405_);
v___x_1417_ = lean_nat_shiftr(v_x_1411_, v_precision_1406_);
v___x_1418_ = lean_unsigned_to_nat(1u);
v___x_1419_ = lean_nat_add(v___x_1417_, v___x_1418_);
lean_dec(v___x_1417_);
v___x_1420_ = lean_nat_mul(v___x_1419_, v_side_1408_);
lean_dec(v___x_1419_);
v___x_1421_ = lean_nat_dec_le(v_width_1405_, v___x_1420_);
if (v___x_1421_ == 0)
{
lean_dec(v_width_1405_);
v___y_1413_ = v___x_1420_;
goto v___jp_1412_;
}
else
{
lean_dec(v___x_1420_);
v___y_1413_ = v_width_1405_;
goto v___jp_1412_;
}
v___jp_1412_:
{
lean_object* v___x_1414_; lean_object* v___x_1415_; uint8_t v___x_1416_; 
v___x_1414_ = lean_nat_sub(v___y_1413_, v_x_1411_);
lean_dec(v_x_1411_);
lean_dec(v___y_1413_);
v___x_1415_ = lean_nat_add(v_pos_1407_, v___x_1414_);
lean_dec(v___x_1414_);
v___x_1416_ = lean_nat_dec_le(v_n_1404_, v___x_1415_);
if (v___x_1416_ == 0)
{
return v___x_1415_;
}
else
{
lean_dec(v___x_1415_);
lean_inc(v_n_1404_);
return v_n_1404_;
}
}
}
else
{
lean_dec(v_width_1405_);
lean_inc(v_pos_1407_);
return v_pos_1407_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_spanWithSide___boxed(lean_object* v_n_1422_, lean_object* v_width_1423_, lean_object* v_precision_1424_, lean_object* v_pos_1425_, lean_object* v_side_1426_){
_start:
{
lean_object* v_res_1427_; 
v_res_1427_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_spanWithSide(v_n_1422_, v_width_1423_, v_precision_1424_, v_pos_1425_, v_side_1426_);
lean_dec(v_side_1426_);
lean_dec(v_pos_1425_);
lean_dec(v_precision_1424_);
lean_dec(v_n_1422_);
return v_res_1427_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_PreparedSelector_select_match__1_splitter___redArg(lean_object* v_x_1428_, lean_object* v_h__1_1429_, lean_object* v_h__2_1430_){
_start:
{
if (lean_obj_tag(v_x_1428_) == 0)
{
lean_object* v___x_1431_; lean_object* v___x_1432_; 
lean_dec(v_h__2_1430_);
v___x_1431_ = lean_box(0);
v___x_1432_ = lean_apply_1(v_h__1_1429_, v___x_1431_);
return v___x_1432_;
}
else
{
lean_object* v_val_1433_; lean_object* v___x_1434_; 
lean_dec(v_h__1_1429_);
v_val_1433_ = lean_ctor_get(v_x_1428_, 0);
lean_inc(v_val_1433_);
lean_dec_ref_known(v_x_1428_, 1);
v___x_1434_ = lean_apply_1(v_h__2_1430_, v_val_1433_);
return v___x_1434_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_MultiLookup_PreparedSelector_select_match__1_splitter(lean_object* v_motive_1435_, lean_object* v_x_1436_, lean_object* v_h__1_1437_, lean_object* v_h__2_1438_){
_start:
{
if (lean_obj_tag(v_x_1436_) == 0)
{
lean_object* v___x_1439_; lean_object* v___x_1440_; 
lean_dec(v_h__2_1438_);
v___x_1439_ = lean_box(0);
v___x_1440_ = lean_apply_1(v_h__1_1437_, v___x_1439_);
return v___x_1440_;
}
else
{
lean_object* v_val_1441_; lean_object* v___x_1442_; 
lean_dec(v_h__1_1437_);
v_val_1441_ = lean_ctor_get(v_x_1436_, 0);
lean_inc(v_val_1441_);
lean_dec_ref_known(v_x_1436_, 1);
v___x_1442_ = lean_apply_1(v_h__2_1438_, v_val_1441_);
return v___x_1442_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withSelectedGroup___redArg(lean_object* v_groups_1443_, lean_object* v_width_1444_, lean_object* v_pos_1445_, lean_object* v_missing_1446_, lean_object* v_found_1447_){
_start:
{
lean_object* v_groups_1448_; lean_object* v_entropy_1449_; lean_object* v_precision_1450_; lean_object* v_entropyWidth_1451_; lean_object* v_id_1453_; lean_object* v___x_1459_; uint8_t v___x_1460_; 
v_groups_1448_ = lean_ctor_get(v_groups_1443_, 0);
v_entropy_1449_ = lean_ctor_get(v_groups_1443_, 1);
v_precision_1450_ = lean_ctor_get(v_groups_1443_, 2);
v_entropyWidth_1451_ = lean_ctor_get(v_groups_1443_, 3);
v___x_1459_ = lean_unsigned_to_nat(0u);
v___x_1460_ = lean_nat_dec_eq(v_precision_1450_, v___x_1459_);
if (v___x_1460_ == 0)
{
lean_object* v___x_1461_; lean_object* v___x_1462_; lean_object* v___x_1463_; lean_object* v___x_1464_; lean_object* v___x_1465_; lean_object* v_t_1466_; lean_object* v___x_1467_; uint8_t v___x_1468_; 
v___x_1461_ = lean_nat_div(v_pos_1445_, v_width_1444_);
v___x_1462_ = lean_nat_shiftr(v___x_1461_, v_precision_1450_);
lean_dec(v___x_1461_);
v___x_1463_ = lean_nat_mul(v___x_1462_, v_entropyWidth_1451_);
lean_dec(v___x_1462_);
v___x_1464_ = lean_nat_mod(v_pos_1445_, v_width_1444_);
v___x_1465_ = lean_nat_shiftr(v___x_1464_, v_precision_1450_);
lean_dec(v___x_1464_);
v_t_1466_ = lean_nat_add(v___x_1463_, v___x_1465_);
lean_dec(v___x_1465_);
lean_dec(v___x_1463_);
v___x_1467_ = lean_array_get_size(v_entropy_1449_);
v___x_1468_ = lean_nat_dec_lt(v_t_1466_, v___x_1467_);
if (v___x_1468_ == 0)
{
lean_object* v___x_1469_; 
lean_dec(v_t_1466_);
lean_dec(v_found_1447_);
v___x_1469_ = lean_apply_1(v_missing_1446_, lean_box(0));
return v___x_1469_;
}
else
{
lean_object* v___x_1470_; 
v___x_1470_ = lean_array_fget_borrowed(v_entropy_1449_, v_t_1466_);
lean_dec(v_t_1466_);
v_id_1453_ = v___x_1470_;
goto v___jp_1452_;
}
}
else
{
v_id_1453_ = v___x_1459_;
goto v___jp_1452_;
}
v___jp_1452_:
{
lean_object* v___x_1454_; uint8_t v___x_1455_; 
v___x_1454_ = lean_array_get_size(v_groups_1448_);
v___x_1455_ = lean_nat_dec_lt(v_id_1453_, v___x_1454_);
if (v___x_1455_ == 0)
{
lean_object* v___x_1456_; 
lean_dec(v_found_1447_);
v___x_1456_ = lean_apply_1(v_missing_1446_, lean_box(0));
return v___x_1456_;
}
else
{
lean_object* v___x_1457_; lean_object* v___x_1458_; 
lean_dec(v_missing_1446_);
v___x_1457_ = lean_array_fget_borrowed(v_groups_1448_, v_id_1453_);
lean_inc(v___x_1457_);
v___x_1458_ = lean_apply_2(v_found_1447_, v___x_1457_, lean_box(0));
return v___x_1458_;
}
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withSelectedGroup___redArg___boxed(lean_object* v_groups_1471_, lean_object* v_width_1472_, lean_object* v_pos_1473_, lean_object* v_missing_1474_, lean_object* v_found_1475_){
_start:
{
lean_object* v_res_1476_; 
v_res_1476_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withSelectedGroup___redArg(v_groups_1471_, v_width_1472_, v_pos_1473_, v_missing_1474_, v_found_1475_);
lean_dec(v_pos_1473_);
lean_dec(v_width_1472_);
lean_dec_ref(v_groups_1471_);
return v_res_1476_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withSelectedGroup(lean_object* v_cs_1477_, lean_object* v_lim_1478_, lean_object* v_00_u03b1_1479_, lean_object* v_groups_1480_, lean_object* v_width_1481_, lean_object* v_pos_1482_, lean_object* v_missing_1483_, lean_object* v_found_1484_){
_start:
{
lean_object* v_groups_1485_; lean_object* v_entropy_1486_; lean_object* v_precision_1487_; lean_object* v_entropyWidth_1488_; lean_object* v_id_1490_; lean_object* v___x_1496_; uint8_t v___x_1497_; 
v_groups_1485_ = lean_ctor_get(v_groups_1480_, 0);
v_entropy_1486_ = lean_ctor_get(v_groups_1480_, 1);
v_precision_1487_ = lean_ctor_get(v_groups_1480_, 2);
v_entropyWidth_1488_ = lean_ctor_get(v_groups_1480_, 3);
v___x_1496_ = lean_unsigned_to_nat(0u);
v___x_1497_ = lean_nat_dec_eq(v_precision_1487_, v___x_1496_);
if (v___x_1497_ == 0)
{
lean_object* v___x_1498_; lean_object* v___x_1499_; lean_object* v___x_1500_; lean_object* v___x_1501_; lean_object* v___x_1502_; lean_object* v_t_1503_; lean_object* v___x_1504_; uint8_t v___x_1505_; 
v___x_1498_ = lean_nat_div(v_pos_1482_, v_width_1481_);
v___x_1499_ = lean_nat_shiftr(v___x_1498_, v_precision_1487_);
lean_dec(v___x_1498_);
v___x_1500_ = lean_nat_mul(v___x_1499_, v_entropyWidth_1488_);
lean_dec(v___x_1499_);
v___x_1501_ = lean_nat_mod(v_pos_1482_, v_width_1481_);
v___x_1502_ = lean_nat_shiftr(v___x_1501_, v_precision_1487_);
lean_dec(v___x_1501_);
v_t_1503_ = lean_nat_add(v___x_1500_, v___x_1502_);
lean_dec(v___x_1502_);
lean_dec(v___x_1500_);
v___x_1504_ = lean_array_get_size(v_entropy_1486_);
v___x_1505_ = lean_nat_dec_lt(v_t_1503_, v___x_1504_);
if (v___x_1505_ == 0)
{
lean_object* v___x_1506_; 
lean_dec(v_t_1503_);
lean_dec(v_found_1484_);
v___x_1506_ = lean_apply_1(v_missing_1483_, lean_box(0));
return v___x_1506_;
}
else
{
lean_object* v___x_1507_; 
v___x_1507_ = lean_array_fget_borrowed(v_entropy_1486_, v_t_1503_);
lean_dec(v_t_1503_);
v_id_1490_ = v___x_1507_;
goto v___jp_1489_;
}
}
else
{
v_id_1490_ = v___x_1496_;
goto v___jp_1489_;
}
v___jp_1489_:
{
lean_object* v___x_1491_; uint8_t v___x_1492_; 
v___x_1491_ = lean_array_get_size(v_groups_1485_);
v___x_1492_ = lean_nat_dec_lt(v_id_1490_, v___x_1491_);
if (v___x_1492_ == 0)
{
lean_object* v___x_1493_; 
lean_dec(v_found_1484_);
v___x_1493_ = lean_apply_1(v_missing_1483_, lean_box(0));
return v___x_1493_;
}
else
{
lean_object* v___x_1494_; lean_object* v___x_1495_; 
lean_dec(v_missing_1483_);
v___x_1494_ = lean_array_fget_borrowed(v_groups_1485_, v_id_1490_);
lean_inc(v___x_1494_);
v___x_1495_ = lean_apply_2(v_found_1484_, v___x_1494_, lean_box(0));
return v___x_1495_;
}
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withSelectedGroup___boxed(lean_object* v_cs_1508_, lean_object* v_lim_1509_, lean_object* v_00_u03b1_1510_, lean_object* v_groups_1511_, lean_object* v_width_1512_, lean_object* v_pos_1513_, lean_object* v_missing_1514_, lean_object* v_found_1515_){
_start:
{
lean_object* v_res_1516_; 
v_res_1516_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withSelectedGroup(v_cs_1508_, v_lim_1509_, v_00_u03b1_1510_, v_groups_1511_, v_width_1512_, v_pos_1513_, v_missing_1514_, v_found_1515_);
lean_dec(v_pos_1513_);
lean_dec(v_width_1512_);
lean_dec_ref(v_groups_1511_);
lean_dec(v_lim_1509_);
lean_dec(v_cs_1508_);
return v_res_1516_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_withGroup___redArg(lean_object* v_groups_1517_, lean_object* v_width_1518_, lean_object* v_pos_1519_, lean_object* v_missing_1520_, lean_object* v_found_1521_){
_start:
{
lean_object* v_groups_1525_; lean_object* v_entropy_1526_; lean_object* v_precision_1527_; lean_object* v_entropyWidth_1528_; lean_object* v_id_1530_; lean_object* v___x_1535_; uint8_t v___x_1536_; 
v_groups_1525_ = lean_ctor_get(v_groups_1517_, 0);
v_entropy_1526_ = lean_ctor_get(v_groups_1517_, 1);
v_precision_1527_ = lean_ctor_get(v_groups_1517_, 2);
v_entropyWidth_1528_ = lean_ctor_get(v_groups_1517_, 3);
v___x_1535_ = lean_unsigned_to_nat(0u);
v___x_1536_ = lean_nat_dec_eq(v_precision_1527_, v___x_1535_);
if (v___x_1536_ == 0)
{
lean_object* v___x_1537_; lean_object* v___x_1538_; lean_object* v___x_1539_; lean_object* v___x_1540_; lean_object* v___x_1541_; lean_object* v_t_1542_; lean_object* v___x_1543_; uint8_t v___x_1544_; 
v___x_1537_ = lean_nat_div(v_pos_1519_, v_width_1518_);
v___x_1538_ = lean_nat_shiftr(v___x_1537_, v_precision_1527_);
lean_dec(v___x_1537_);
v___x_1539_ = lean_nat_mul(v___x_1538_, v_entropyWidth_1528_);
lean_dec(v___x_1538_);
v___x_1540_ = lean_nat_mod(v_pos_1519_, v_width_1518_);
v___x_1541_ = lean_nat_shiftr(v___x_1540_, v_precision_1527_);
lean_dec(v___x_1540_);
v_t_1542_ = lean_nat_add(v___x_1539_, v___x_1541_);
lean_dec(v___x_1541_);
lean_dec(v___x_1539_);
v___x_1543_ = lean_array_get_size(v_entropy_1526_);
v___x_1544_ = lean_nat_dec_lt(v_t_1542_, v___x_1543_);
if (v___x_1544_ == 0)
{
lean_dec(v_t_1542_);
lean_dec(v_found_1521_);
goto v___jp_1522_;
}
else
{
lean_object* v___x_1545_; 
v___x_1545_ = lean_array_fget_borrowed(v_entropy_1526_, v_t_1542_);
lean_dec(v_t_1542_);
v_id_1530_ = v___x_1545_;
goto v___jp_1529_;
}
}
else
{
v_id_1530_ = v___x_1535_;
goto v___jp_1529_;
}
v___jp_1522_:
{
lean_object* v___x_1523_; lean_object* v___x_1524_; 
v___x_1523_ = lean_box(0);
v___x_1524_ = lean_apply_1(v_missing_1520_, v___x_1523_);
return v___x_1524_;
}
v___jp_1529_:
{
lean_object* v___x_1531_; uint8_t v___x_1532_; 
v___x_1531_ = lean_array_get_size(v_groups_1525_);
v___x_1532_ = lean_nat_dec_lt(v_id_1530_, v___x_1531_);
if (v___x_1532_ == 0)
{
lean_dec(v_found_1521_);
goto v___jp_1522_;
}
else
{
lean_object* v___x_1533_; lean_object* v___x_1534_; 
lean_dec(v_missing_1520_);
v___x_1533_ = lean_array_fget_borrowed(v_groups_1525_, v_id_1530_);
lean_inc(v___x_1533_);
v___x_1534_ = lean_apply_1(v_found_1521_, v___x_1533_);
return v___x_1534_;
}
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_withGroup___redArg___boxed(lean_object* v_groups_1546_, lean_object* v_width_1547_, lean_object* v_pos_1548_, lean_object* v_missing_1549_, lean_object* v_found_1550_){
_start:
{
lean_object* v_res_1551_; 
v_res_1551_ = lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_withGroup___redArg(v_groups_1546_, v_width_1547_, v_pos_1548_, v_missing_1549_, v_found_1550_);
lean_dec(v_pos_1548_);
lean_dec(v_width_1547_);
lean_dec_ref(v_groups_1546_);
return v_res_1551_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_withGroup(lean_object* v_cs_1552_, lean_object* v_lim_1553_, lean_object* v_00_u03b1_1554_, lean_object* v_groups_1555_, lean_object* v_width_1556_, lean_object* v_pos_1557_, lean_object* v_missing_1558_, lean_object* v_found_1559_){
_start:
{
lean_object* v_groups_1563_; lean_object* v_entropy_1564_; lean_object* v_precision_1565_; lean_object* v_entropyWidth_1566_; lean_object* v_id_1568_; lean_object* v___x_1573_; uint8_t v___x_1574_; 
v_groups_1563_ = lean_ctor_get(v_groups_1555_, 0);
v_entropy_1564_ = lean_ctor_get(v_groups_1555_, 1);
v_precision_1565_ = lean_ctor_get(v_groups_1555_, 2);
v_entropyWidth_1566_ = lean_ctor_get(v_groups_1555_, 3);
v___x_1573_ = lean_unsigned_to_nat(0u);
v___x_1574_ = lean_nat_dec_eq(v_precision_1565_, v___x_1573_);
if (v___x_1574_ == 0)
{
lean_object* v___x_1575_; lean_object* v___x_1576_; lean_object* v___x_1577_; lean_object* v___x_1578_; lean_object* v___x_1579_; lean_object* v_t_1580_; lean_object* v___x_1581_; uint8_t v___x_1582_; 
v___x_1575_ = lean_nat_div(v_pos_1557_, v_width_1556_);
v___x_1576_ = lean_nat_shiftr(v___x_1575_, v_precision_1565_);
lean_dec(v___x_1575_);
v___x_1577_ = lean_nat_mul(v___x_1576_, v_entropyWidth_1566_);
lean_dec(v___x_1576_);
v___x_1578_ = lean_nat_mod(v_pos_1557_, v_width_1556_);
v___x_1579_ = lean_nat_shiftr(v___x_1578_, v_precision_1565_);
lean_dec(v___x_1578_);
v_t_1580_ = lean_nat_add(v___x_1577_, v___x_1579_);
lean_dec(v___x_1579_);
lean_dec(v___x_1577_);
v___x_1581_ = lean_array_get_size(v_entropy_1564_);
v___x_1582_ = lean_nat_dec_lt(v_t_1580_, v___x_1581_);
if (v___x_1582_ == 0)
{
lean_dec(v_t_1580_);
lean_dec(v_found_1559_);
goto v___jp_1560_;
}
else
{
lean_object* v___x_1583_; 
v___x_1583_ = lean_array_fget_borrowed(v_entropy_1564_, v_t_1580_);
lean_dec(v_t_1580_);
v_id_1568_ = v___x_1583_;
goto v___jp_1567_;
}
}
else
{
v_id_1568_ = v___x_1573_;
goto v___jp_1567_;
}
v___jp_1560_:
{
lean_object* v___x_1561_; lean_object* v___x_1562_; 
v___x_1561_ = lean_box(0);
v___x_1562_ = lean_apply_1(v_missing_1558_, v___x_1561_);
return v___x_1562_;
}
v___jp_1567_:
{
lean_object* v___x_1569_; uint8_t v___x_1570_; 
v___x_1569_ = lean_array_get_size(v_groups_1563_);
v___x_1570_ = lean_nat_dec_lt(v_id_1568_, v___x_1569_);
if (v___x_1570_ == 0)
{
lean_dec(v_found_1559_);
goto v___jp_1560_;
}
else
{
lean_object* v___x_1571_; lean_object* v___x_1572_; 
lean_dec(v_missing_1558_);
v___x_1571_ = lean_array_fget_borrowed(v_groups_1563_, v_id_1568_);
lean_inc(v___x_1571_);
v___x_1572_ = lean_apply_1(v_found_1559_, v___x_1571_);
return v___x_1572_;
}
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_withGroup___boxed(lean_object* v_cs_1584_, lean_object* v_lim_1585_, lean_object* v_00_u03b1_1586_, lean_object* v_groups_1587_, lean_object* v_width_1588_, lean_object* v_pos_1589_, lean_object* v_missing_1590_, lean_object* v_found_1591_){
_start:
{
lean_object* v_res_1592_; 
v_res_1592_ = lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_withGroup(v_cs_1584_, v_lim_1585_, v_00_u03b1_1586_, v_groups_1587_, v_width_1588_, v_pos_1589_, v_missing_1590_, v_found_1591_);
lean_dec(v_pos_1589_);
lean_dec(v_width_1588_);
lean_dec_ref(v_groups_1587_);
lean_dec(v_lim_1585_);
lean_dec(v_cs_1584_);
return v_res_1592_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withSpan___redArg(lean_object* v_groups_1593_, lean_object* v_n_1594_, lean_object* v_width_1595_, lean_object* v_pos_1596_, lean_object* v_side_1597_, lean_object* v_cached_1598_, lean_object* v_stop_1599_, lean_object* v_missing_1600_, lean_object* v_found_1601_){
_start:
{
lean_object* v___y_1603_; lean_object* v___y_1604_; lean_object* v___y_1605_; uint8_t v___x_1614_; 
v___x_1614_ = lean_nat_dec_lt(v_pos_1596_, v_stop_1599_);
if (v___x_1614_ == 0)
{
lean_object* v_groups_1615_; lean_object* v_entropy_1616_; lean_object* v_precision_1617_; lean_object* v_entropyWidth_1618_; lean_object* v_id_1620_; lean_object* v___x_1633_; uint8_t v___x_1634_; 
lean_dec(v_stop_1599_);
lean_dec_ref(v_cached_1598_);
v_groups_1615_ = lean_ctor_get(v_groups_1593_, 0);
v_entropy_1616_ = lean_ctor_get(v_groups_1593_, 1);
v_precision_1617_ = lean_ctor_get(v_groups_1593_, 2);
v_entropyWidth_1618_ = lean_ctor_get(v_groups_1593_, 3);
v___x_1633_ = lean_unsigned_to_nat(0u);
v___x_1634_ = lean_nat_dec_eq(v_precision_1617_, v___x_1633_);
if (v___x_1634_ == 0)
{
lean_object* v___x_1635_; lean_object* v___x_1636_; lean_object* v___x_1637_; lean_object* v___x_1638_; lean_object* v___x_1639_; lean_object* v_t_1640_; lean_object* v___x_1641_; uint8_t v___x_1642_; 
v___x_1635_ = lean_nat_div(v_pos_1596_, v_width_1595_);
v___x_1636_ = lean_nat_shiftr(v___x_1635_, v_precision_1617_);
lean_dec(v___x_1635_);
v___x_1637_ = lean_nat_mul(v___x_1636_, v_entropyWidth_1618_);
lean_dec(v___x_1636_);
v___x_1638_ = lean_nat_mod(v_pos_1596_, v_width_1595_);
v___x_1639_ = lean_nat_shiftr(v___x_1638_, v_precision_1617_);
lean_dec(v___x_1638_);
v_t_1640_ = lean_nat_add(v___x_1637_, v___x_1639_);
lean_dec(v___x_1639_);
lean_dec(v___x_1637_);
v___x_1641_ = lean_array_get_size(v_entropy_1616_);
v___x_1642_ = lean_nat_dec_lt(v_t_1640_, v___x_1641_);
if (v___x_1642_ == 0)
{
lean_dec(v_t_1640_);
lean_dec(v_found_1601_);
lean_dec(v_pos_1596_);
lean_dec(v_width_1595_);
lean_dec(v_n_1594_);
goto v___jp_1611_;
}
else
{
lean_object* v___x_1643_; 
v___x_1643_ = lean_array_fget_borrowed(v_entropy_1616_, v_t_1640_);
lean_dec(v_t_1640_);
v_id_1620_ = v___x_1643_;
goto v___jp_1619_;
}
}
else
{
v_id_1620_ = v___x_1633_;
goto v___jp_1619_;
}
v___jp_1619_:
{
lean_object* v___x_1621_; uint8_t v___x_1622_; 
v___x_1621_ = lean_array_get_size(v_groups_1615_);
v___x_1622_ = lean_nat_dec_lt(v_id_1620_, v___x_1621_);
if (v___x_1622_ == 0)
{
lean_dec(v_found_1601_);
lean_dec(v_pos_1596_);
lean_dec(v_width_1595_);
lean_dec(v_n_1594_);
goto v___jp_1611_;
}
else
{
lean_object* v___x_1623_; lean_object* v___x_1624_; uint8_t v___x_1625_; 
lean_dec(v_missing_1600_);
v___x_1623_ = lean_array_fget_borrowed(v_groups_1615_, v_id_1620_);
v___x_1624_ = lean_unsigned_to_nat(0u);
v___x_1625_ = lean_nat_dec_eq(v_side_1597_, v___x_1624_);
if (v___x_1625_ == 0)
{
lean_object* v_x_1626_; lean_object* v___x_1627_; lean_object* v___x_1628_; lean_object* v___x_1629_; lean_object* v___x_1630_; uint8_t v___x_1631_; 
v_x_1626_ = lean_nat_mod(v_pos_1596_, v_width_1595_);
v___x_1627_ = lean_nat_shiftr(v_x_1626_, v_precision_1617_);
v___x_1628_ = lean_unsigned_to_nat(1u);
v___x_1629_ = lean_nat_add(v___x_1627_, v___x_1628_);
lean_dec(v___x_1627_);
v___x_1630_ = lean_nat_mul(v___x_1629_, v_side_1597_);
lean_dec(v___x_1629_);
v___x_1631_ = lean_nat_dec_le(v_width_1595_, v___x_1630_);
if (v___x_1631_ == 0)
{
lean_dec(v_width_1595_);
lean_inc(v___x_1623_);
v___y_1603_ = v___x_1623_;
v___y_1604_ = v_x_1626_;
v___y_1605_ = v___x_1630_;
goto v___jp_1602_;
}
else
{
lean_dec(v___x_1630_);
lean_inc(v___x_1623_);
v___y_1603_ = v___x_1623_;
v___y_1604_ = v_x_1626_;
v___y_1605_ = v_width_1595_;
goto v___jp_1602_;
}
}
else
{
lean_object* v___x_1632_; 
lean_dec(v_width_1595_);
lean_dec(v_n_1594_);
lean_inc(v___x_1623_);
v___x_1632_ = lean_apply_3(v_found_1601_, v___x_1623_, v_pos_1596_, lean_box(0));
return v___x_1632_;
}
}
}
}
else
{
lean_object* v___x_1644_; 
lean_dec(v_missing_1600_);
lean_dec(v_pos_1596_);
lean_dec(v_width_1595_);
lean_dec(v_n_1594_);
v___x_1644_ = lean_apply_3(v_found_1601_, v_cached_1598_, v_stop_1599_, lean_box(0));
return v___x_1644_;
}
v___jp_1602_:
{
lean_object* v___x_1606_; lean_object* v___x_1607_; uint8_t v___x_1608_; 
v___x_1606_ = lean_nat_sub(v___y_1605_, v___y_1604_);
lean_dec(v___y_1604_);
lean_dec(v___y_1605_);
v___x_1607_ = lean_nat_add(v_pos_1596_, v___x_1606_);
lean_dec(v___x_1606_);
lean_dec(v_pos_1596_);
v___x_1608_ = lean_nat_dec_le(v_n_1594_, v___x_1607_);
if (v___x_1608_ == 0)
{
lean_object* v___x_1609_; 
lean_dec(v_n_1594_);
v___x_1609_ = lean_apply_3(v_found_1601_, v___y_1603_, v___x_1607_, lean_box(0));
return v___x_1609_;
}
else
{
lean_object* v___x_1610_; 
lean_dec(v___x_1607_);
v___x_1610_ = lean_apply_3(v_found_1601_, v___y_1603_, v_n_1594_, lean_box(0));
return v___x_1610_;
}
}
v___jp_1611_:
{
lean_object* v___x_1612_; lean_object* v___x_1613_; 
v___x_1612_ = lean_box(0);
v___x_1613_ = lean_apply_1(v_missing_1600_, v___x_1612_);
return v___x_1613_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withSpan___redArg___boxed(lean_object* v_groups_1645_, lean_object* v_n_1646_, lean_object* v_width_1647_, lean_object* v_pos_1648_, lean_object* v_side_1649_, lean_object* v_cached_1650_, lean_object* v_stop_1651_, lean_object* v_missing_1652_, lean_object* v_found_1653_){
_start:
{
lean_object* v_res_1654_; 
v_res_1654_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withSpan___redArg(v_groups_1645_, v_n_1646_, v_width_1647_, v_pos_1648_, v_side_1649_, v_cached_1650_, v_stop_1651_, v_missing_1652_, v_found_1653_);
lean_dec(v_side_1649_);
lean_dec_ref(v_groups_1645_);
return v_res_1654_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withSpan(lean_object* v_cs_1655_, lean_object* v_lim_1656_, lean_object* v_00_u03b1_1657_, lean_object* v_groups_1658_, lean_object* v_n_1659_, lean_object* v_width_1660_, lean_object* v_pos_1661_, lean_object* v_side_1662_, lean_object* v_hs_1663_, lean_object* v_cached_1664_, lean_object* v_stop_1665_, lean_object* v_valid_1666_, lean_object* v_missing_1667_, lean_object* v_found_1668_){
_start:
{
lean_object* v___y_1670_; lean_object* v___y_1671_; lean_object* v___y_1672_; uint8_t v___x_1681_; 
v___x_1681_ = lean_nat_dec_lt(v_pos_1661_, v_stop_1665_);
if (v___x_1681_ == 0)
{
lean_object* v_groups_1682_; lean_object* v_entropy_1683_; lean_object* v_precision_1684_; lean_object* v_entropyWidth_1685_; lean_object* v_id_1687_; lean_object* v___x_1700_; uint8_t v___x_1701_; 
lean_dec(v_stop_1665_);
lean_dec_ref(v_cached_1664_);
v_groups_1682_ = lean_ctor_get(v_groups_1658_, 0);
v_entropy_1683_ = lean_ctor_get(v_groups_1658_, 1);
v_precision_1684_ = lean_ctor_get(v_groups_1658_, 2);
v_entropyWidth_1685_ = lean_ctor_get(v_groups_1658_, 3);
v___x_1700_ = lean_unsigned_to_nat(0u);
v___x_1701_ = lean_nat_dec_eq(v_precision_1684_, v___x_1700_);
if (v___x_1701_ == 0)
{
lean_object* v___x_1702_; lean_object* v___x_1703_; lean_object* v___x_1704_; lean_object* v___x_1705_; lean_object* v___x_1706_; lean_object* v_t_1707_; lean_object* v___x_1708_; uint8_t v___x_1709_; 
v___x_1702_ = lean_nat_div(v_pos_1661_, v_width_1660_);
v___x_1703_ = lean_nat_shiftr(v___x_1702_, v_precision_1684_);
lean_dec(v___x_1702_);
v___x_1704_ = lean_nat_mul(v___x_1703_, v_entropyWidth_1685_);
lean_dec(v___x_1703_);
v___x_1705_ = lean_nat_mod(v_pos_1661_, v_width_1660_);
v___x_1706_ = lean_nat_shiftr(v___x_1705_, v_precision_1684_);
lean_dec(v___x_1705_);
v_t_1707_ = lean_nat_add(v___x_1704_, v___x_1706_);
lean_dec(v___x_1706_);
lean_dec(v___x_1704_);
v___x_1708_ = lean_array_get_size(v_entropy_1683_);
v___x_1709_ = lean_nat_dec_lt(v_t_1707_, v___x_1708_);
if (v___x_1709_ == 0)
{
lean_dec(v_t_1707_);
lean_dec(v_found_1668_);
lean_dec(v_pos_1661_);
lean_dec(v_width_1660_);
lean_dec(v_n_1659_);
goto v___jp_1678_;
}
else
{
lean_object* v___x_1710_; 
v___x_1710_ = lean_array_fget_borrowed(v_entropy_1683_, v_t_1707_);
lean_dec(v_t_1707_);
v_id_1687_ = v___x_1710_;
goto v___jp_1686_;
}
}
else
{
v_id_1687_ = v___x_1700_;
goto v___jp_1686_;
}
v___jp_1686_:
{
lean_object* v___x_1688_; uint8_t v___x_1689_; 
v___x_1688_ = lean_array_get_size(v_groups_1682_);
v___x_1689_ = lean_nat_dec_lt(v_id_1687_, v___x_1688_);
if (v___x_1689_ == 0)
{
lean_dec(v_found_1668_);
lean_dec(v_pos_1661_);
lean_dec(v_width_1660_);
lean_dec(v_n_1659_);
goto v___jp_1678_;
}
else
{
lean_object* v___x_1690_; lean_object* v___x_1691_; uint8_t v___x_1692_; 
lean_dec(v_missing_1667_);
v___x_1690_ = lean_array_fget_borrowed(v_groups_1682_, v_id_1687_);
v___x_1691_ = lean_unsigned_to_nat(0u);
v___x_1692_ = lean_nat_dec_eq(v_side_1662_, v___x_1691_);
if (v___x_1692_ == 0)
{
lean_object* v_x_1693_; lean_object* v___x_1694_; lean_object* v___x_1695_; lean_object* v___x_1696_; lean_object* v___x_1697_; uint8_t v___x_1698_; 
v_x_1693_ = lean_nat_mod(v_pos_1661_, v_width_1660_);
v___x_1694_ = lean_nat_shiftr(v_x_1693_, v_precision_1684_);
v___x_1695_ = lean_unsigned_to_nat(1u);
v___x_1696_ = lean_nat_add(v___x_1694_, v___x_1695_);
lean_dec(v___x_1694_);
v___x_1697_ = lean_nat_mul(v___x_1696_, v_side_1662_);
lean_dec(v___x_1696_);
v___x_1698_ = lean_nat_dec_le(v_width_1660_, v___x_1697_);
if (v___x_1698_ == 0)
{
lean_dec(v_width_1660_);
lean_inc(v___x_1690_);
v___y_1670_ = v___x_1690_;
v___y_1671_ = v_x_1693_;
v___y_1672_ = v___x_1697_;
goto v___jp_1669_;
}
else
{
lean_dec(v___x_1697_);
lean_inc(v___x_1690_);
v___y_1670_ = v___x_1690_;
v___y_1671_ = v_x_1693_;
v___y_1672_ = v_width_1660_;
goto v___jp_1669_;
}
}
else
{
lean_object* v___x_1699_; 
lean_dec(v_width_1660_);
lean_dec(v_n_1659_);
lean_inc(v___x_1690_);
v___x_1699_ = lean_apply_3(v_found_1668_, v___x_1690_, v_pos_1661_, lean_box(0));
return v___x_1699_;
}
}
}
}
else
{
lean_object* v___x_1711_; 
lean_dec(v_missing_1667_);
lean_dec(v_pos_1661_);
lean_dec(v_width_1660_);
lean_dec(v_n_1659_);
v___x_1711_ = lean_apply_3(v_found_1668_, v_cached_1664_, v_stop_1665_, lean_box(0));
return v___x_1711_;
}
v___jp_1669_:
{
lean_object* v___x_1673_; lean_object* v___x_1674_; uint8_t v___x_1675_; 
v___x_1673_ = lean_nat_sub(v___y_1672_, v___y_1671_);
lean_dec(v___y_1671_);
lean_dec(v___y_1672_);
v___x_1674_ = lean_nat_add(v_pos_1661_, v___x_1673_);
lean_dec(v___x_1673_);
lean_dec(v_pos_1661_);
v___x_1675_ = lean_nat_dec_le(v_n_1659_, v___x_1674_);
if (v___x_1675_ == 0)
{
lean_object* v___x_1676_; 
lean_dec(v_n_1659_);
v___x_1676_ = lean_apply_3(v_found_1668_, v___y_1670_, v___x_1674_, lean_box(0));
return v___x_1676_;
}
else
{
lean_object* v___x_1677_; 
lean_dec(v___x_1674_);
v___x_1677_ = lean_apply_3(v_found_1668_, v___y_1670_, v_n_1659_, lean_box(0));
return v___x_1677_;
}
}
v___jp_1678_:
{
lean_object* v___x_1679_; lean_object* v___x_1680_; 
v___x_1679_ = lean_box(0);
v___x_1680_ = lean_apply_1(v_missing_1667_, v___x_1679_);
return v___x_1680_;
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withSpan___boxed(lean_object* v_cs_1712_, lean_object* v_lim_1713_, lean_object* v_00_u03b1_1714_, lean_object* v_groups_1715_, lean_object* v_n_1716_, lean_object* v_width_1717_, lean_object* v_pos_1718_, lean_object* v_side_1719_, lean_object* v_hs_1720_, lean_object* v_cached_1721_, lean_object* v_stop_1722_, lean_object* v_valid_1723_, lean_object* v_missing_1724_, lean_object* v_found_1725_){
_start:
{
lean_object* v_res_1726_; 
v_res_1726_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withSpan(v_cs_1712_, v_lim_1713_, v_00_u03b1_1714_, v_groups_1715_, v_n_1716_, v_width_1717_, v_pos_1718_, v_side_1719_, v_hs_1720_, v_cached_1721_, v_stop_1722_, v_valid_1723_, v_missing_1724_, v_found_1725_);
lean_dec(v_side_1719_);
lean_dec_ref(v_groups_1715_);
lean_dec(v_lim_1713_);
lean_dec(v_cs_1712_);
return v_res_1726_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___redArg(lean_object* v_b_1732_, lean_object* v_n_1733_, lean_object* v_cs_1734_, lean_object* v_width_1735_, lean_object* v_groups_1736_, lean_object* v_base_1737_, uint64_t v_word_1738_, uint32_t v_al_1739_, uint32_t v_used_1740_, lean_object* v_pixels_1741_, lean_object* v_cache_1742_, lean_object* v_pos_1743_, lean_object* v_side_1744_, lean_object* v_cached_1745_, lean_object* v_stop_1746_){
_start:
{
lean_object* v___y_1750_; lean_object* v___y_1751_; uint32_t v_px_1752_; uint32_t v_off_1753_; lean_object* v___y_1761_; lean_object* v___y_1762_; lean_object* v_rr_1763_; lean_object* v_v_1764_; lean_object* v_c_1765_; lean_object* v_j_1766_; lean_object* v___y_1832_; lean_object* v___y_1833_; lean_object* v_sym_1834_; lean_object* v_r_u2081_1835_; lean_object* v___y_1871_; lean_object* v___y_1872_; uint32_t v_g_1873_; lean_object* v_red_1874_; lean_object* v_blue_1875_; lean_object* v_result_1876_; uint32_t v___y_1906_; lean_object* v___y_1907_; uint32_t v___y_1908_; uint32_t v___y_1909_; lean_object* v___y_1910_; uint32_t v___y_1911_; lean_object* v___y_1912_; lean_object* v___y_1913_; uint32_t v___y_1914_; uint32_t v___y_1915_; uint32_t v___y_1916_; lean_object* v___y_1944_; lean_object* v___y_1945_; uint32_t v_g_1946_; lean_object* v_red_1947_; lean_object* v_result_1948_; uint32_t v___y_1966_; lean_object* v___y_1967_; uint32_t v___y_1968_; uint32_t v___y_1969_; lean_object* v___y_1970_; uint32_t v___y_1971_; lean_object* v___y_1972_; lean_object* v___y_1973_; uint32_t v___y_1974_; uint32_t v___y_1975_; lean_object* v___y_2014_; lean_object* v___y_2015_; uint32_t v_g_2016_; lean_object* v_result_2017_; lean_object* v___y_2035_; uint32_t v___y_2036_; uint32_t v___y_2037_; lean_object* v___y_2038_; uint32_t v___y_2039_; uint32_t v___y_2040_; lean_object* v___y_2041_; lean_object* v___y_2042_; uint32_t v___y_2043_; lean_object* v___y_2080_; lean_object* v___y_2081_; lean_object* v___y_2082_; lean_object* v___y_2083_; uint32_t v___y_2084_; lean_object* v_group_2159_; lean_object* v_bound_2160_; lean_object* v___y_2194_; lean_object* v___y_2195_; lean_object* v___y_2196_; uint8_t v___x_2200_; 
v___x_2200_ = lean_nat_dec_le(v_n_1733_, v_pos_1743_);
if (v___x_2200_ == 0)
{
uint32_t v___x_2201_; uint8_t v___x_2202_; 
v___x_2201_ = 24;
v___x_2202_ = lean_uint32_dec_le(v_used_1740_, v___x_2201_);
if (v___x_2202_ == 0)
{ w34_refill++; }
if (v___x_2202_ == 0)
{
lean_object* v___x_2203_; lean_object* v_cur_2204_; lean_object* v_start_2205_; lean_object* v_limit_2206_; lean_object* v_pos_2207_; lean_object* v___x_2208_; lean_object* v___x_2209_; lean_object* v___x_2210_; lean_object* v___x_2211_; lean_object* v___x_2212_; lean_object* v___x_2213_; lean_object* v___x_2214_; uint8_t v___x_2215_; 
v___x_2203_ = lean_uint32_to_nat(v_used_1740_);
v_cur_2204_ = lp_lean_x2dwebp_LeanWebP_Lookup8_advance___redArg(v_base_1737_, v___x_2203_);
lean_dec(v___x_2203_);
v_start_2205_ = lean_ctor_get(v_cur_2204_, 0);
v_limit_2206_ = lean_ctor_get(v_cur_2204_, 1);
v_pos_2207_ = lean_ctor_get(v_cur_2204_, 2);
v___x_2208_ = lean_unsigned_to_nat(3u);
v___x_2209_ = lean_nat_shiftr(v_pos_2207_, v___x_2208_);
v___x_2210_ = lean_nat_add(v_start_2205_, v___x_2209_);
lean_dec(v___x_2209_);
v___x_2211_ = lean_unsigned_to_nat(7u);
v___x_2212_ = lean_nat_add(v___x_2210_, v___x_2211_);
v___x_2213_ = lean_unsigned_to_nat(1u);
v___x_2214_ = lean_nat_add(v___x_2212_, v___x_2213_);
v___x_2215_ = lean_nat_dec_le(v___x_2214_, v_limit_2206_);
lean_dec(v___x_2214_);
if (v___x_2215_ == 0)
{
lean_object* v___x_2216_; 
lean_dec(v___x_2212_);
lean_dec(v___x_2210_);
lean_dec(v_stop_1746_);
lean_dec_ref(v_cached_1745_);
w34_refill_fallback++;
v___x_2216_ = lp_lean_x2dwebp_LeanWebP_Fast_MultiLookup_loop___redArg(v_b_1732_, v_n_1733_, v_cs_1734_, v_width_1735_, v_groups_1736_, v_cur_2204_, v_pixels_1741_, v_cache_1742_, v_pos_1743_);
lean_dec(v_width_1735_);
lean_dec(v_n_1733_);
return v___x_2216_;
}
else
{
uint8_t v___x_2217_; lean_object* v___x_2218_; uint8_t v___x_2219_; lean_object* v___x_2220_; lean_object* v___x_2221_; uint8_t v___x_2222_; lean_object* v___x_2223_; uint8_t v___x_2224_; lean_object* v___x_2225_; lean_object* v___x_2226_; uint8_t v___x_2227_; lean_object* v___x_2228_; lean_object* v___x_2229_; uint8_t v___x_2230_; lean_object* v___x_2231_; lean_object* v___x_2232_; uint8_t v___x_2233_; uint8_t v___x_2234_; uint64_t v___x_2235_; uint64_t v___x_2236_; uint64_t v___x_2237_; uint64_t v___x_2238_; uint64_t v___x_2239_; uint64_t v___x_2240_; uint64_t v___x_2241_; uint64_t v___x_2242_; uint64_t v___x_2243_; uint64_t v___x_2244_; uint64_t v___x_2245_; uint64_t v___x_2246_; uint64_t v___x_2247_; uint64_t v___x_2248_; uint64_t v___x_2249_; uint64_t v___x_2250_; uint64_t v___x_2251_; uint64_t v___x_2252_; uint64_t v___x_2253_; uint64_t v___x_2254_; uint64_t v___x_2255_; uint64_t v___x_2256_; uint64_t v___x_2257_; uint64_t v___x_2258_; uint64_t v___x_2259_; uint64_t v___x_2260_; uint64_t v___x_2261_; uint64_t v___x_2262_; uint64_t v___x_2263_; lean_object* v___x_2264_; lean_object* v___x_2265_; uint32_t v___x_2266_; uint32_t v___x_2267_; 
v___x_2217_ = lean_byte_array_fget(v_b_1732_, v___x_2210_);
v___x_2218_ = lean_nat_add(v___x_2210_, v___x_2213_);
v___x_2219_ = lean_byte_array_fget(v_b_1732_, v___x_2218_);
lean_dec(v___x_2218_);
v___x_2220_ = lean_unsigned_to_nat(2u);
v___x_2221_ = lean_nat_add(v___x_2210_, v___x_2220_);
v___x_2222_ = lean_byte_array_fget(v_b_1732_, v___x_2221_);
lean_dec(v___x_2221_);
v___x_2223_ = lean_nat_add(v___x_2210_, v___x_2208_);
v___x_2224_ = lean_byte_array_fget(v_b_1732_, v___x_2223_);
lean_dec(v___x_2223_);
v___x_2225_ = lean_unsigned_to_nat(4u);
v___x_2226_ = lean_nat_add(v___x_2210_, v___x_2225_);
v___x_2227_ = lean_byte_array_fget(v_b_1732_, v___x_2226_);
lean_dec(v___x_2226_);
v___x_2228_ = lean_unsigned_to_nat(5u);
v___x_2229_ = lean_nat_add(v___x_2210_, v___x_2228_);
v___x_2230_ = lean_byte_array_fget(v_b_1732_, v___x_2229_);
lean_dec(v___x_2229_);
v___x_2231_ = lean_unsigned_to_nat(6u);
v___x_2232_ = lean_nat_add(v___x_2210_, v___x_2231_);
lean_dec(v___x_2210_);
v___x_2233_ = lean_byte_array_fget(v_b_1732_, v___x_2232_);
lean_dec(v___x_2232_);
v___x_2234_ = lean_byte_array_fget(v_b_1732_, v___x_2212_);
lean_dec(v___x_2212_);
v___x_2235_ = lean_uint8_to_uint64(v___x_2217_);
v___x_2236_ = lean_uint8_to_uint64(v___x_2219_);
v___x_2237_ = 8ULL;
v___x_2238_ = lean_uint64_shift_left(v___x_2236_, v___x_2237_);
v___x_2239_ = lean_uint64_lor(v___x_2235_, v___x_2238_);
v___x_2240_ = lean_uint8_to_uint64(v___x_2222_);
v___x_2241_ = 16ULL;
v___x_2242_ = lean_uint64_shift_left(v___x_2240_, v___x_2241_);
v___x_2243_ = lean_uint64_lor(v___x_2239_, v___x_2242_);
v___x_2244_ = lean_uint8_to_uint64(v___x_2224_);
v___x_2245_ = 24ULL;
v___x_2246_ = lean_uint64_shift_left(v___x_2244_, v___x_2245_);
v___x_2247_ = lean_uint64_lor(v___x_2243_, v___x_2246_);
v___x_2248_ = lean_uint8_to_uint64(v___x_2227_);
v___x_2249_ = 32ULL;
v___x_2250_ = lean_uint64_shift_left(v___x_2248_, v___x_2249_);
v___x_2251_ = lean_uint64_lor(v___x_2247_, v___x_2250_);
v___x_2252_ = lean_uint8_to_uint64(v___x_2230_);
v___x_2253_ = 40ULL;
v___x_2254_ = lean_uint64_shift_left(v___x_2252_, v___x_2253_);
v___x_2255_ = lean_uint64_lor(v___x_2251_, v___x_2254_);
v___x_2256_ = lean_uint8_to_uint64(v___x_2233_);
v___x_2257_ = 48ULL;
v___x_2258_ = lean_uint64_shift_left(v___x_2256_, v___x_2257_);
v___x_2259_ = lean_uint64_lor(v___x_2255_, v___x_2258_);
v___x_2260_ = lean_uint8_to_uint64(v___x_2234_);
v___x_2261_ = 56ULL;
v___x_2262_ = lean_uint64_shift_left(v___x_2260_, v___x_2261_);
v___x_2263_ = lean_uint64_lor(v___x_2259_, v___x_2262_);
v___x_2264_ = lean_unsigned_to_nat(8u);
v___x_2265_ = lean_nat_mod(v_pos_2207_, v___x_2264_);
v___x_2266_ = lean_uint32_of_nat(v___x_2265_);
lean_dec(v___x_2265_);
v___x_2267_ = 0;
w34_refill_success++;
v_base_1737_ = v_cur_2204_;
v_word_1738_ = v___x_2263_;
v_al_1739_ = v___x_2266_;
v_used_1740_ = v___x_2267_;
goto _start;
}
}
else
{
uint8_t v___x_2269_; 
v___x_2269_ = lean_nat_dec_lt(v_pos_1743_, v_stop_1746_);
if (v___x_2269_ == 0)
{ w34_span_end++; }
if (v___x_2269_ == 0)
{
lean_object* v_groups_2270_; lean_object* v_entropy_2271_; lean_object* v_precision_2272_; lean_object* v_entropyWidth_2273_; lean_object* v_id_2275_; lean_object* v___x_2287_; uint8_t v___x_2288_; 
lean_dec(v_stop_1746_);
lean_dec_ref(v_cached_1745_);
v_groups_2270_ = lean_ctor_get(v_groups_1736_, 0);
v_entropy_2271_ = lean_ctor_get(v_groups_1736_, 1);
v_precision_2272_ = lean_ctor_get(v_groups_1736_, 2);
v_entropyWidth_2273_ = lean_ctor_get(v_groups_1736_, 3);
v___x_2287_ = lean_unsigned_to_nat(0u);
v___x_2288_ = lean_nat_dec_eq(v_precision_2272_, v___x_2287_);
if (v___x_2288_ == 0)
{
lean_object* v___x_2289_; lean_object* v___x_2290_; lean_object* v___x_2291_; lean_object* v___x_2292_; lean_object* v___x_2293_; lean_object* v_t_2294_; lean_object* v___x_2295_; uint8_t v___x_2296_; 
v___x_2289_ = lean_nat_div(v_pos_1743_, v_width_1735_);
v___x_2290_ = lean_nat_shiftr(v___x_2289_, v_precision_2272_);
lean_dec(v___x_2289_);
v___x_2291_ = lean_nat_mul(v___x_2290_, v_entropyWidth_2273_);
lean_dec(v___x_2290_);
v___x_2292_ = lean_nat_mod(v_pos_1743_, v_width_1735_);
v___x_2293_ = lean_nat_shiftr(v___x_2292_, v_precision_2272_);
lean_dec(v___x_2292_);
v_t_2294_ = lean_nat_add(v___x_2291_, v___x_2293_);
lean_dec(v___x_2293_);
lean_dec(v___x_2291_);
v___x_2295_ = lean_array_get_size(v_entropy_2271_);
v___x_2296_ = lean_nat_dec_lt(v_t_2294_, v___x_2295_);
if (v___x_2296_ == 0)
{
lean_dec(v_t_2294_);
lean_dec(v_pos_1743_);
lean_dec_ref(v_cache_1742_);
lean_dec_ref(v_pixels_1741_);
lean_dec_ref(v_base_1737_);
lean_dec(v_width_1735_);
lean_dec(v_n_1733_);
goto v___jp_1747_;
}
else
{
lean_object* v___x_2297_; 
v___x_2297_ = lean_array_fget_borrowed(v_entropy_2271_, v_t_2294_);
lean_dec(v_t_2294_);
v_id_2275_ = v___x_2297_;
goto v___jp_2274_;
}
}
else
{
v_id_2275_ = v___x_2287_;
goto v___jp_2274_;
}
v___jp_2274_:
{
lean_object* v___x_2276_; uint8_t v___x_2277_; 
v___x_2276_ = lean_array_get_size(v_groups_2270_);
v___x_2277_ = lean_nat_dec_lt(v_id_2275_, v___x_2276_);
if (v___x_2277_ == 0)
{
lean_dec(v_pos_1743_);
lean_dec_ref(v_cache_1742_);
lean_dec_ref(v_pixels_1741_);
lean_dec_ref(v_base_1737_);
lean_dec(v_width_1735_);
lean_dec(v_n_1733_);
goto v___jp_1747_;
}
else
{
lean_object* v___x_2278_; lean_object* v___x_2279_; uint8_t v___x_2280_; 
v___x_2278_ = lean_array_fget_borrowed(v_groups_2270_, v_id_2275_);
v___x_2279_ = lean_unsigned_to_nat(0u);
v___x_2280_ = lean_nat_dec_eq(v_side_1744_, v___x_2279_);
if (v___x_2280_ == 0)
{
lean_object* v_x_2281_; lean_object* v___x_2282_; lean_object* v___x_2283_; lean_object* v___x_2284_; lean_object* v___x_2285_; uint8_t v___x_2286_; 
v_x_2281_ = lean_nat_mod(v_pos_1743_, v_width_1735_);
v___x_2282_ = lean_nat_shiftr(v_x_2281_, v_precision_2272_);
v___x_2283_ = lean_unsigned_to_nat(1u);
v___x_2284_ = lean_nat_add(v___x_2282_, v___x_2283_);
lean_dec(v___x_2282_);
v___x_2285_ = lean_nat_mul(v___x_2284_, v_side_1744_);
lean_dec(v___x_2284_);
v___x_2286_ = lean_nat_dec_le(v_width_1735_, v___x_2285_);
if (v___x_2286_ == 0)
{
lean_inc(v___x_2278_);
v___y_2194_ = v_x_2281_;
v___y_2195_ = v___x_2278_;
v___y_2196_ = v___x_2285_;
goto v___jp_2193_;
}
else
{
lean_dec(v___x_2285_);
lean_inc(v_width_1735_);
lean_inc(v___x_2278_);
v___y_2194_ = v_x_2281_;
v___y_2195_ = v___x_2278_;
v___y_2196_ = v_width_1735_;
goto v___jp_2193_;
}
}
else
{
lean_inc(v_pos_1743_);
lean_inc(v___x_2278_);
v_group_2159_ = v___x_2278_;
v_bound_2160_ = v_pos_1743_;
goto v___jp_2158_;
}
}
}
}
else
{
v_group_2159_ = v_cached_1745_;
v_bound_2160_ = v_stop_1746_;
goto v___jp_2158_;
}
}
}
else
{
lean_object* v___x_2298_; lean_object* v___x_2299_; lean_object* v___x_2300_; lean_object* v___x_2301_; 
lean_dec(v_stop_1746_);
lean_dec_ref(v_cached_1745_);
lean_dec(v_pos_1743_);
lean_dec_ref(v_cache_1742_);
lean_dec(v_width_1735_);
lean_dec(v_n_1733_);
v___x_2298_ = lean_uint32_to_nat(v_used_1740_);
v___x_2299_ = lp_lean_x2dwebp_LeanWebP_Lookup8_advance___redArg(v_base_1737_, v___x_2298_);
lean_dec(v___x_2298_);
v___x_2300_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_2300_, 0, v_pixels_1741_);
lean_ctor_set(v___x_2300_, 1, v___x_2299_);
v___x_2301_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_2301_, 0, v___x_2300_);
return v___x_2301_;
}
v___jp_1747_:
{
lean_object* v___x_1748_; 
v___x_1748_ = ((lean_object*)(lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___redArg___closed__2));
return v___x_1748_;
}
v___jp_1749_:
{
lean_object* v___x_1754_; lean_object* v___x_1755_; lean_object* v___x_1756_; lean_object* v___x_1757_; lean_object* v___x_1758_; 
v___x_1754_ = lean_box_uint32(v_px_1752_);
v___x_1755_ = lean_array_fset(v_pixels_1741_, v_pos_1743_, v___x_1754_);
v___x_1756_ = lp_lean_x2dwebp_LeanWebP_Fast_ColorCache_insert(v_cs_1734_, v_cache_1742_, v_px_1752_);
v___x_1757_ = lean_unsigned_to_nat(1u);
v___x_1758_ = lean_nat_add(v_pos_1743_, v___x_1757_);
lean_dec(v_pos_1743_);
v_used_1740_ = v_off_1753_;
v_pixels_1741_ = v___x_1755_;
v_cache_1742_ = v___x_1756_;
v_pos_1743_ = v___x_1758_;
v_cached_1745_ = v___y_1750_;
v_stop_1746_ = v___y_1751_;
goto _start;
}
v___jp_1760_:
{
lean_object* v_start_1767_; lean_object* v_limit_1768_; lean_object* v_pos_1769_; lean_object* v___x_1770_; lean_object* v___x_1771_; lean_object* v___x_1772_; lean_object* v___x_1773_; lean_object* v___x_1774_; lean_object* v___x_1775_; lean_object* v___x_1776_; uint8_t v___x_1777_; 
v_start_1767_ = lean_ctor_get(v_rr_1763_, 0);
v_limit_1768_ = lean_ctor_get(v_rr_1763_, 1);
v_pos_1769_ = lean_ctor_get(v_rr_1763_, 2);
v___x_1770_ = lean_unsigned_to_nat(3u);
v___x_1771_ = lean_nat_shiftr(v_pos_1769_, v___x_1770_);
v___x_1772_ = lean_nat_add(v_start_1767_, v___x_1771_);
lean_dec(v___x_1771_);
v___x_1773_ = lean_unsigned_to_nat(7u);
v___x_1774_ = lean_nat_add(v___x_1772_, v___x_1773_);
v___x_1775_ = lean_unsigned_to_nat(1u);
v___x_1776_ = lean_nat_add(v___x_1774_, v___x_1775_);
v___x_1777_ = lean_nat_dec_le(v___x_1776_, v_limit_1768_);
lean_dec(v___x_1776_);
if (v___x_1777_ == 0)
{
lean_object* v___x_1778_; 
lean_dec(v___x_1774_);
lean_dec(v___x_1772_);
lean_dec(v___y_1762_);
lean_dec_ref(v___y_1761_);
v___x_1778_ = lp_lean_x2dwebp_LeanWebP_Fast_MultiLookup_loop___redArg(v_b_1732_, v_n_1733_, v_cs_1734_, v_width_1735_, v_groups_1736_, v_rr_1763_, v_v_1764_, v_c_1765_, v_j_1766_);
lean_dec(v_width_1735_);
lean_dec(v_n_1733_);
return v___x_1778_;
}
else
{
uint8_t v___x_1779_; lean_object* v___x_1780_; uint8_t v___x_1781_; lean_object* v___x_1782_; lean_object* v___x_1783_; uint8_t v___x_1784_; lean_object* v___x_1785_; uint8_t v___x_1786_; lean_object* v___x_1787_; lean_object* v___x_1788_; uint8_t v___x_1789_; lean_object* v___x_1790_; lean_object* v___x_1791_; uint8_t v___x_1792_; lean_object* v___x_1793_; lean_object* v___x_1794_; uint8_t v___x_1795_; uint8_t v___x_1796_; uint64_t v___x_1797_; uint64_t v___x_1798_; uint64_t v___x_1799_; uint64_t v___x_1800_; uint64_t v___x_1801_; uint64_t v___x_1802_; uint64_t v___x_1803_; uint64_t v___x_1804_; uint64_t v___x_1805_; uint64_t v___x_1806_; uint64_t v___x_1807_; uint64_t v___x_1808_; uint64_t v___x_1809_; uint64_t v___x_1810_; uint64_t v___x_1811_; uint64_t v___x_1812_; uint64_t v___x_1813_; uint64_t v___x_1814_; uint64_t v___x_1815_; uint64_t v___x_1816_; uint64_t v___x_1817_; uint64_t v___x_1818_; uint64_t v___x_1819_; uint64_t v___x_1820_; uint64_t v___x_1821_; uint64_t v___x_1822_; uint64_t v___x_1823_; uint64_t v___x_1824_; uint64_t v___x_1825_; lean_object* v___x_1826_; lean_object* v___x_1827_; uint32_t v___x_1828_; uint32_t v___x_1829_; 
v___x_1779_ = lean_byte_array_fget(v_b_1732_, v___x_1772_);
v___x_1780_ = lean_nat_add(v___x_1772_, v___x_1775_);
v___x_1781_ = lean_byte_array_fget(v_b_1732_, v___x_1780_);
lean_dec(v___x_1780_);
v___x_1782_ = lean_unsigned_to_nat(2u);
v___x_1783_ = lean_nat_add(v___x_1772_, v___x_1782_);
v___x_1784_ = lean_byte_array_fget(v_b_1732_, v___x_1783_);
lean_dec(v___x_1783_);
v___x_1785_ = lean_nat_add(v___x_1772_, v___x_1770_);
v___x_1786_ = lean_byte_array_fget(v_b_1732_, v___x_1785_);
lean_dec(v___x_1785_);
v___x_1787_ = lean_unsigned_to_nat(4u);
v___x_1788_ = lean_nat_add(v___x_1772_, v___x_1787_);
v___x_1789_ = lean_byte_array_fget(v_b_1732_, v___x_1788_);
lean_dec(v___x_1788_);
v___x_1790_ = lean_unsigned_to_nat(5u);
v___x_1791_ = lean_nat_add(v___x_1772_, v___x_1790_);
v___x_1792_ = lean_byte_array_fget(v_b_1732_, v___x_1791_);
lean_dec(v___x_1791_);
v___x_1793_ = lean_unsigned_to_nat(6u);
v___x_1794_ = lean_nat_add(v___x_1772_, v___x_1793_);
lean_dec(v___x_1772_);
v___x_1795_ = lean_byte_array_fget(v_b_1732_, v___x_1794_);
lean_dec(v___x_1794_);
v___x_1796_ = lean_byte_array_fget(v_b_1732_, v___x_1774_);
lean_dec(v___x_1774_);
v___x_1797_ = lean_uint8_to_uint64(v___x_1779_);
v___x_1798_ = lean_uint8_to_uint64(v___x_1781_);
v___x_1799_ = 8ULL;
v___x_1800_ = lean_uint64_shift_left(v___x_1798_, v___x_1799_);
v___x_1801_ = lean_uint64_lor(v___x_1797_, v___x_1800_);
v___x_1802_ = lean_uint8_to_uint64(v___x_1784_);
v___x_1803_ = 16ULL;
v___x_1804_ = lean_uint64_shift_left(v___x_1802_, v___x_1803_);
v___x_1805_ = lean_uint64_lor(v___x_1801_, v___x_1804_);
v___x_1806_ = lean_uint8_to_uint64(v___x_1786_);
v___x_1807_ = 24ULL;
v___x_1808_ = lean_uint64_shift_left(v___x_1806_, v___x_1807_);
v___x_1809_ = lean_uint64_lor(v___x_1805_, v___x_1808_);
v___x_1810_ = lean_uint8_to_uint64(v___x_1789_);
v___x_1811_ = 32ULL;
v___x_1812_ = lean_uint64_shift_left(v___x_1810_, v___x_1811_);
v___x_1813_ = lean_uint64_lor(v___x_1809_, v___x_1812_);
v___x_1814_ = lean_uint8_to_uint64(v___x_1792_);
v___x_1815_ = 40ULL;
v___x_1816_ = lean_uint64_shift_left(v___x_1814_, v___x_1815_);
v___x_1817_ = lean_uint64_lor(v___x_1813_, v___x_1816_);
v___x_1818_ = lean_uint8_to_uint64(v___x_1795_);
v___x_1819_ = 48ULL;
v___x_1820_ = lean_uint64_shift_left(v___x_1818_, v___x_1819_);
v___x_1821_ = lean_uint64_lor(v___x_1817_, v___x_1820_);
v___x_1822_ = lean_uint8_to_uint64(v___x_1796_);
v___x_1823_ = 56ULL;
v___x_1824_ = lean_uint64_shift_left(v___x_1822_, v___x_1823_);
v___x_1825_ = lean_uint64_lor(v___x_1821_, v___x_1824_);
v___x_1826_ = lean_unsigned_to_nat(8u);
v___x_1827_ = lean_nat_mod(v_pos_1769_, v___x_1826_);
v___x_1828_ = lean_uint32_of_nat(v___x_1827_);
lean_dec(v___x_1827_);
v___x_1829_ = 0;
v_base_1737_ = v_rr_1763_;
v_word_1738_ = v___x_1825_;
v_al_1739_ = v___x_1828_;
v_used_1740_ = v___x_1829_;
v_pixels_1741_ = v_v_1764_;
v_cache_1742_ = v_c_1765_;
v_pos_1743_ = v_j_1766_;
v_cached_1745_ = v___y_1761_;
v_stop_1746_ = v___y_1762_;
goto _start;
}
}
v___jp_1831_:
{
lean_object* v___x_1836_; 
v___x_1836_ = lp_lean_x2dwebp_LeanWebP_Lz77_prefixValue___redArg(v_b_1732_, v_sym_1834_, v_r_u2081_1835_);
lean_dec(v_sym_1834_);
if (lean_obj_tag(v___x_1836_) == 0)
{
lean_object* v___x_1837_; 
lean_dec_ref_known(v___x_1836_, 1);
lean_dec(v___y_1833_);
lean_dec_ref(v___y_1832_);
lean_dec(v_pos_1743_);
lean_dec_ref(v_cache_1742_);
lean_dec_ref(v_pixels_1741_);
lean_dec(v_width_1735_);
lean_dec(v_n_1733_);
v___x_1837_ = ((lean_object*)(lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__0));
return v___x_1837_;
}
else
{
lean_object* v_a_1838_; lean_object* v_codes_1839_; lean_object* v_tables_1840_; lean_object* v_fst_1841_; lean_object* v_snd_1842_; lean_object* v_dist_1843_; lean_object* v_dist_1844_; lean_object* v___x_1845_; 
v_a_1838_ = lean_ctor_get(v___x_1836_, 0);
lean_inc(v_a_1838_);
lean_dec_ref_known(v___x_1836_, 1);
v_codes_1839_ = lean_ctor_get(v___y_1832_, 0);
v_tables_1840_ = lean_ctor_get(v___y_1832_, 1);
v_fst_1841_ = lean_ctor_get(v_a_1838_, 0);
lean_inc(v_fst_1841_);
v_snd_1842_ = lean_ctor_get(v_a_1838_, 1);
lean_inc(v_snd_1842_);
lean_dec(v_a_1838_);
v_dist_1843_ = lean_ctor_get(v_codes_1839_, 4);
v_dist_1844_ = lean_ctor_get(v_tables_1840_, 4);
lean_inc_ref(v_dist_1843_);
v___x_1845_ = lp_lean_x2dwebp_LeanWebP_WideSymbol_fresh___redArg(v_b_1732_, v_dist_1843_, v_dist_1844_, v_snd_1842_);
if (lean_obj_tag(v___x_1845_) == 0)
{
lean_object* v_a_1846_; lean_object* v___x_1848_; uint8_t v_isShared_1849_; uint8_t v_isSharedCheck_1853_; 
lean_dec(v_fst_1841_);
lean_dec(v___y_1833_);
lean_dec_ref(v___y_1832_);
lean_dec(v_pos_1743_);
lean_dec_ref(v_cache_1742_);
lean_dec_ref(v_pixels_1741_);
lean_dec(v_width_1735_);
lean_dec(v_n_1733_);
v_a_1846_ = lean_ctor_get(v___x_1845_, 0);
v_isSharedCheck_1853_ = !lean_is_exclusive(v___x_1845_);
if (v_isSharedCheck_1853_ == 0)
{
v___x_1848_ = v___x_1845_;
v_isShared_1849_ = v_isSharedCheck_1853_;
goto v_resetjp_1847_;
}
else
{
lean_inc(v_a_1846_);
lean_dec(v___x_1845_);
v___x_1848_ = lean_box(0);
v_isShared_1849_ = v_isSharedCheck_1853_;
goto v_resetjp_1847_;
}
v_resetjp_1847_:
{
lean_object* v___x_1851_; 
if (v_isShared_1849_ == 0)
{
v___x_1851_ = v___x_1848_;
goto v_reusejp_1850_;
}
else
{
lean_object* v_reuseFailAlloc_1852_; 
v_reuseFailAlloc_1852_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1852_, 0, v_a_1846_);
v___x_1851_ = v_reuseFailAlloc_1852_;
goto v_reusejp_1850_;
}
v_reusejp_1850_:
{
return v___x_1851_;
}
}
}
else
{
lean_object* v_a_1854_; lean_object* v_fst_1855_; lean_object* v_snd_1856_; lean_object* v___x_1857_; 
v_a_1854_ = lean_ctor_get(v___x_1845_, 0);
lean_inc(v_a_1854_);
lean_dec_ref_known(v___x_1845_, 1);
v_fst_1855_ = lean_ctor_get(v_a_1854_, 0);
lean_inc(v_fst_1855_);
v_snd_1856_ = lean_ctor_get(v_a_1854_, 1);
lean_inc(v_snd_1856_);
lean_dec(v_a_1854_);
v___x_1857_ = lp_lean_x2dwebp_LeanWebP_Lz77_prefixValue___redArg(v_b_1732_, v_fst_1855_, v_snd_1856_);
lean_dec(v_fst_1855_);
if (lean_obj_tag(v___x_1857_) == 0)
{
lean_object* v___x_1858_; 
lean_dec_ref_known(v___x_1857_, 1);
lean_dec(v_fst_1841_);
lean_dec(v___y_1833_);
lean_dec_ref(v___y_1832_);
lean_dec(v_pos_1743_);
lean_dec_ref(v_cache_1742_);
lean_dec_ref(v_pixels_1741_);
lean_dec(v_width_1735_);
lean_dec(v_n_1733_);
v___x_1858_ = ((lean_object*)(lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__0));
return v___x_1858_;
}
else
{
lean_object* v_a_1859_; lean_object* v_fst_1860_; lean_object* v_snd_1861_; lean_object* v_dist_1862_; uint8_t v___x_1863_; 
v_a_1859_ = lean_ctor_get(v___x_1857_, 0);
lean_inc(v_a_1859_);
lean_dec_ref_known(v___x_1857_, 1);
v_fst_1860_ = lean_ctor_get(v_a_1859_, 0);
lean_inc(v_fst_1860_);
v_snd_1861_ = lean_ctor_get(v_a_1859_, 1);
lean_inc(v_snd_1861_);
lean_dec(v_a_1859_);
v_dist_1862_ = lp_lean_x2dwebp_LeanWebP_Lz77_planeCodeToDistance___redArg(v_width_1735_, v_fst_1860_);
lean_dec(v_fst_1860_);
v___x_1863_ = lean_nat_dec_le(v_dist_1862_, v_pos_1743_);
if (v___x_1863_ == 0)
{
lean_object* v___x_1864_; 
lean_dec(v_dist_1862_);
lean_dec(v_snd_1861_);
lean_dec(v_fst_1841_);
lean_dec(v___y_1833_);
lean_dec_ref(v___y_1832_);
lean_dec(v_pos_1743_);
lean_dec_ref(v_cache_1742_);
lean_dec_ref(v_pixels_1741_);
lean_dec(v_width_1735_);
lean_dec(v_n_1733_);
v___x_1864_ = ((lean_object*)(lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__3));
return v___x_1864_;
}
else
{
lean_object* v___x_1865_; uint8_t v___x_1866_; 
v___x_1865_ = lean_nat_add(v_pos_1743_, v_fst_1841_);
v___x_1866_ = lean_nat_dec_le(v___x_1865_, v_n_1733_);
if (v___x_1866_ == 0)
{
lean_object* v___x_1867_; 
lean_dec(v___x_1865_);
lean_dec(v_dist_1862_);
lean_dec(v_snd_1861_);
lean_dec(v_fst_1841_);
lean_dec(v___y_1833_);
lean_dec_ref(v___y_1832_);
lean_dec(v_pos_1743_);
lean_dec_ref(v_cache_1742_);
lean_dec_ref(v_pixels_1741_);
lean_dec(v_width_1735_);
lean_dec(v_n_1733_);
v___x_1867_ = ((lean_object*)(lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_coldWith___redArg___closed__6));
return v___x_1867_;
}
else
{
lean_object* v_copied_1868_; lean_object* v___x_1869_; 
lean_inc(v_fst_1841_);
lean_inc(v_pos_1743_);
v_copied_1868_ = lp_lean_x2dwebp_LeanWebP_WordCopy_copy___redArg(v_pixels_1741_, v_pos_1743_, v_dist_1862_, v_fst_1841_);
lean_dec(v_dist_1862_);
v___x_1869_ = lp_lean_x2dwebp_LeanWebP_Fast_RunSlots_insertRun___redArg(v_cs_1734_, v_cache_1742_, v_copied_1868_, v_pos_1743_, v_fst_1841_);
v___y_1761_ = v___y_1832_;
v___y_1762_ = v___y_1833_;
v_rr_1763_ = v_snd_1861_;
v_v_1764_ = v_copied_1868_;
v_c_1765_ = v___x_1869_;
v_j_1766_ = v___x_1865_;
goto v___jp_1760_;
}
}
}
}
}
}
v___jp_1870_:
{
if (lean_obj_tag(v_result_1876_) == 0)
{
lean_object* v_a_1877_; lean_object* v___x_1879_; uint8_t v_isShared_1880_; uint8_t v_isSharedCheck_1884_; 
lean_dec(v_blue_1875_);
lean_dec(v_red_1874_);
lean_dec(v___y_1872_);
lean_dec_ref(v___y_1871_);
lean_dec(v_pos_1743_);
lean_dec_ref(v_cache_1742_);
lean_dec_ref(v_pixels_1741_);
lean_dec(v_width_1735_);
lean_dec(v_n_1733_);
v_a_1877_ = lean_ctor_get(v_result_1876_, 0);
v_isSharedCheck_1884_ = !lean_is_exclusive(v_result_1876_);
if (v_isSharedCheck_1884_ == 0)
{
v___x_1879_ = v_result_1876_;
v_isShared_1880_ = v_isSharedCheck_1884_;
goto v_resetjp_1878_;
}
else
{
lean_inc(v_a_1877_);
lean_dec(v_result_1876_);
v___x_1879_ = lean_box(0);
v_isShared_1880_ = v_isSharedCheck_1884_;
goto v_resetjp_1878_;
}
v_resetjp_1878_:
{
lean_object* v___x_1882_; 
if (v_isShared_1880_ == 0)
{
v___x_1882_ = v___x_1879_;
goto v_reusejp_1881_;
}
else
{
lean_object* v_reuseFailAlloc_1883_; 
v_reuseFailAlloc_1883_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1883_, 0, v_a_1877_);
v___x_1882_ = v_reuseFailAlloc_1883_;
goto v_reusejp_1881_;
}
v_reusejp_1881_:
{
return v___x_1882_;
}
}
}
else
{
lean_object* v_a_1885_; lean_object* v_fst_1886_; lean_object* v_snd_1887_; uint32_t v___x_1888_; uint32_t v___x_1889_; uint32_t v___x_1890_; uint32_t v___x_1891_; uint32_t v___x_1892_; uint32_t v___x_1893_; uint32_t v___x_1894_; uint32_t v___x_1895_; uint32_t v___x_1896_; uint32_t v___x_1897_; uint32_t v___x_1898_; uint32_t v_px_1899_; lean_object* v___x_1900_; lean_object* v___x_1901_; lean_object* v___x_1902_; lean_object* v___x_1903_; lean_object* v___x_1904_; 
v_a_1885_ = lean_ctor_get(v_result_1876_, 0);
lean_inc(v_a_1885_);
lean_dec_ref_known(v_result_1876_, 1);
v_fst_1886_ = lean_ctor_get(v_a_1885_, 0);
lean_inc(v_fst_1886_);
v_snd_1887_ = lean_ctor_get(v_a_1885_, 1);
lean_inc(v_snd_1887_);
lean_dec(v_a_1885_);
v___x_1888_ = lean_uint32_of_nat(v_fst_1886_);
lean_dec(v_fst_1886_);
v___x_1889_ = 24;
v___x_1890_ = lean_uint32_shift_left(v___x_1888_, v___x_1889_);
v___x_1891_ = lean_uint32_of_nat(v_red_1874_);
lean_dec(v_red_1874_);
v___x_1892_ = 16;
v___x_1893_ = lean_uint32_shift_left(v___x_1891_, v___x_1892_);
v___x_1894_ = lean_uint32_lor(v___x_1890_, v___x_1893_);
v___x_1895_ = 8;
v___x_1896_ = lean_uint32_shift_left(v_g_1873_, v___x_1895_);
v___x_1897_ = lean_uint32_lor(v___x_1894_, v___x_1896_);
v___x_1898_ = lean_uint32_of_nat(v_blue_1875_);
lean_dec(v_blue_1875_);
v_px_1899_ = lean_uint32_lor(v___x_1897_, v___x_1898_);
v___x_1900_ = lean_box_uint32(v_px_1899_);
v___x_1901_ = lean_array_fset(v_pixels_1741_, v_pos_1743_, v___x_1900_);
v___x_1902_ = lp_lean_x2dwebp_LeanWebP_Fast_ColorCache_insert(v_cs_1734_, v_cache_1742_, v_px_1899_);
v___x_1903_ = lean_unsigned_to_nat(1u);
v___x_1904_ = lean_nat_add(v_pos_1743_, v___x_1903_);
lean_dec(v_pos_1743_);
v___y_1761_ = v___y_1871_;
v___y_1762_ = v___y_1872_;
v_rr_1763_ = v_snd_1887_;
v_v_1764_ = v___x_1901_;
v_c_1765_ = v___x_1902_;
v_j_1766_ = v___x_1904_;
goto v___jp_1760_;
}
}
v___jp_1905_:
{
uint8_t v___x_1917_; 
v___x_1917_ = lean_uint32_dec_eq(v___y_1916_, v___y_1909_);
if (v___x_1917_ == 0)
{
uint32_t v___x_1918_; uint32_t v_o4_1919_; uint32_t v___x_1920_; uint32_t v___x_1921_; uint32_t v___x_1922_; uint32_t v___x_1923_; uint32_t v___x_1924_; uint32_t v___x_1925_; uint32_t v___x_1926_; uint32_t v___x_1927_; uint32_t v___x_1928_; uint32_t v___x_1929_; uint32_t v___x_1930_; uint32_t v___x_1931_; uint32_t v_px_1932_; 
lean_dec_ref(v___y_1912_);
lean_dec_ref(v___y_1910_);
v___x_1918_ = lean_uint32_mod(v___y_1916_, v___y_1908_);
v_o4_1919_ = lean_uint32_add(v___y_1915_, v___x_1918_);
v___x_1920_ = 4;
v___x_1921_ = lean_uint32_shift_right(v___y_1916_, v___x_1920_);
v___x_1922_ = 24;
v___x_1923_ = lean_uint32_shift_left(v___x_1921_, v___x_1922_);
v___x_1924_ = lean_uint32_shift_right(v___y_1906_, v___x_1920_);
v___x_1925_ = lean_uint32_shift_left(v___x_1924_, v___y_1908_);
v___x_1926_ = lean_uint32_lor(v___x_1923_, v___x_1925_);
v___x_1927_ = lean_uint32_shift_right(v___y_1911_, v___x_1920_);
v___x_1928_ = 8;
v___x_1929_ = lean_uint32_shift_left(v___x_1927_, v___x_1928_);
v___x_1930_ = lean_uint32_lor(v___x_1926_, v___x_1929_);
v___x_1931_ = lean_uint32_shift_right(v___y_1914_, v___x_1920_);
v_px_1932_ = lean_uint32_lor(v___x_1930_, v___x_1931_);
v___y_1750_ = v___y_1907_;
v___y_1751_ = v___y_1913_;
v_px_1752_ = v_px_1932_;
v_off_1753_ = v_o4_1919_;
w34_hit++; goto v___jp_1749_;
}
else
{
lean_object* v_alpha_1933_; lean_object* v_alpha_1934_; uint32_t v___x_1935_; uint32_t v___x_1936_; uint32_t v___x_1937_; lean_object* v___x_1938_; lean_object* v___x_1939_; uint32_t v___x_1940_; lean_object* v___x_1941_; lean_object* v___x_1942_; 
v_alpha_1933_ = lean_ctor_get(v___y_1912_, 3);
lean_inc_ref(v_alpha_1933_);
lean_dec_ref(v___y_1912_);
v_alpha_1934_ = lean_ctor_get(v___y_1910_, 3);
lean_inc(v_alpha_1934_);
lean_dec_ref(v___y_1910_);
v___x_1935_ = 4;
v___x_1936_ = lean_uint32_shift_right(v___y_1911_, v___x_1935_);
v___x_1937_ = lean_uint32_shift_right(v___y_1906_, v___x_1935_);
v___x_1938_ = lean_uint32_to_nat(v___y_1915_);
v___x_1939_ = lean_uint32_to_nat(v___x_1937_);
v___x_1940_ = lean_uint32_shift_right(v___y_1914_, v___x_1935_);
v___x_1941_ = lean_uint32_to_nat(v___x_1940_);
w34_miss_alpha++;
v___x_1942_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_firstAt___redArg(v_b_1732_, v_base_1737_, v_word_1738_, v___x_1938_, v_alpha_1933_, v_alpha_1934_);
lean_dec(v_alpha_1934_);
lean_dec(v___x_1938_);
v___y_1871_ = v___y_1907_;
v___y_1872_ = v___y_1913_;
v_g_1873_ = v___x_1936_;
v_red_1874_ = v___x_1939_;
v_blue_1875_ = v___x_1941_;
v_result_1876_ = v___x_1942_;
goto v___jp_1870_;
}
}
v___jp_1943_:
{
if (lean_obj_tag(v_result_1948_) == 0)
{
lean_object* v_a_1949_; lean_object* v___x_1951_; uint8_t v_isShared_1952_; uint8_t v_isSharedCheck_1956_; 
lean_dec(v_red_1947_);
lean_dec(v___y_1945_);
lean_dec_ref(v___y_1944_);
lean_dec(v_pos_1743_);
lean_dec_ref(v_cache_1742_);
lean_dec_ref(v_pixels_1741_);
lean_dec(v_width_1735_);
lean_dec(v_n_1733_);
v_a_1949_ = lean_ctor_get(v_result_1948_, 0);
v_isSharedCheck_1956_ = !lean_is_exclusive(v_result_1948_);
if (v_isSharedCheck_1956_ == 0)
{
v___x_1951_ = v_result_1948_;
v_isShared_1952_ = v_isSharedCheck_1956_;
goto v_resetjp_1950_;
}
else
{
lean_inc(v_a_1949_);
lean_dec(v_result_1948_);
v___x_1951_ = lean_box(0);
v_isShared_1952_ = v_isSharedCheck_1956_;
goto v_resetjp_1950_;
}
v_resetjp_1950_:
{
lean_object* v___x_1954_; 
if (v_isShared_1952_ == 0)
{
v___x_1954_ = v___x_1951_;
goto v_reusejp_1953_;
}
else
{
lean_object* v_reuseFailAlloc_1955_; 
v_reuseFailAlloc_1955_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1955_, 0, v_a_1949_);
v___x_1954_ = v_reuseFailAlloc_1955_;
goto v_reusejp_1953_;
}
v_reusejp_1953_:
{
return v___x_1954_;
}
}
}
else
{
lean_object* v_a_1957_; lean_object* v_codes_1958_; lean_object* v_tables_1959_; lean_object* v_fst_1960_; lean_object* v_snd_1961_; lean_object* v_alpha_1962_; lean_object* v_alpha_1963_; lean_object* v___x_1964_; 
v_a_1957_ = lean_ctor_get(v_result_1948_, 0);
lean_inc(v_a_1957_);
lean_dec_ref_known(v_result_1948_, 1);
v_codes_1958_ = lean_ctor_get(v___y_1944_, 0);
v_tables_1959_ = lean_ctor_get(v___y_1944_, 1);
v_fst_1960_ = lean_ctor_get(v_a_1957_, 0);
lean_inc(v_fst_1960_);
v_snd_1961_ = lean_ctor_get(v_a_1957_, 1);
lean_inc(v_snd_1961_);
lean_dec(v_a_1957_);
v_alpha_1962_ = lean_ctor_get(v_codes_1958_, 3);
v_alpha_1963_ = lean_ctor_get(v_tables_1959_, 3);
lean_inc_ref(v_alpha_1962_);
v___x_1964_ = lp_lean_x2dwebp_LeanWebP_WideSymbol_fresh___redArg(v_b_1732_, v_alpha_1962_, v_alpha_1963_, v_snd_1961_);
v___y_1871_ = v___y_1944_;
v___y_1872_ = v___y_1945_;
v_g_1873_ = v_g_1946_;
v_red_1874_ = v_red_1947_;
v_blue_1875_ = v_fst_1960_;
v_result_1876_ = v___x_1964_;
goto v___jp_1870_;
}
}
v___jp_1965_:
{
uint8_t v___x_1976_; 
v___x_1976_ = lean_uint32_dec_eq(v___y_1975_, v___y_1969_);
if (v___x_1976_ == 0)
{
lean_object* v_alpha_1977_; uint32_t v___x_1978_; uint32_t v_o3_1979_; 
v_alpha_1977_ = lean_ctor_get(v___y_1970_, 3);
v___x_1978_ = lean_uint32_mod(v___y_1975_, v___y_1968_);
v_o3_1979_ = lean_uint32_add(v___y_1974_, v___x_1978_);
if (lean_obj_tag(v_alpha_1977_) == 0)
{
lean_object* v_alpha_1980_; 
v_alpha_1980_ = lean_ctor_get(v___y_1973_, 3);
if (lean_obj_tag(v_alpha_1980_) == 0)
{
lean_object* v_s_1981_; lean_object* v___x_1982_; uint8_t v___x_1983_; 
v_s_1981_ = lean_ctor_get(v_alpha_1980_, 0);
v___x_1982_ = lean_unsigned_to_nat(268435456u);
v___x_1983_ = lean_nat_dec_lt(v_s_1981_, v___x_1982_);
if (v___x_1983_ == 0)
{
v___y_1906_ = v___y_1966_;
v___y_1907_ = v___y_1967_;
v___y_1908_ = v___y_1968_;
v___y_1909_ = v___y_1969_;
v___y_1910_ = v___y_1970_;
v___y_1911_ = v___y_1971_;
v___y_1912_ = v___y_1973_;
v___y_1913_ = v___y_1972_;
v___y_1914_ = v___y_1975_;
v___y_1915_ = v_o3_1979_;
v___y_1916_ = v___y_1969_;
goto v___jp_1905_;
}
else
{
uint32_t v___x_1984_; uint32_t v___x_1985_; uint32_t v___x_1986_; 
v___x_1984_ = lean_uint32_of_nat(v_s_1981_);
v___x_1985_ = 4;
v___x_1986_ = lean_uint32_shift_left(v___x_1984_, v___x_1985_);
v___y_1906_ = v___y_1966_;
v___y_1907_ = v___y_1967_;
v___y_1908_ = v___y_1968_;
v___y_1909_ = v___y_1969_;
v___y_1910_ = v___y_1970_;
v___y_1911_ = v___y_1971_;
v___y_1912_ = v___y_1973_;
v___y_1913_ = v___y_1972_;
v___y_1914_ = v___y_1975_;
v___y_1915_ = v_o3_1979_;
v___y_1916_ = v___x_1986_;
goto v___jp_1905_;
}
}
else
{
v___y_1906_ = v___y_1966_;
v___y_1907_ = v___y_1967_;
v___y_1908_ = v___y_1968_;
v___y_1909_ = v___y_1969_;
v___y_1910_ = v___y_1970_;
v___y_1911_ = v___y_1971_;
v___y_1912_ = v___y_1973_;
v___y_1913_ = v___y_1972_;
v___y_1914_ = v___y_1975_;
v___y_1915_ = v_o3_1979_;
v___y_1916_ = v___y_1969_;
goto v___jp_1905_;
}
}
else
{
lean_object* v_val_1987_; uint32_t v___x_1988_; uint64_t v___x_1989_; uint64_t v___x_1990_; uint8_t v___x_1991_; size_t v___x_1992_; size_t v___x_1993_; size_t v_i_1994_; uint8_t v_a_1995_; size_t v___x_1996_; uint8_t v_b_1997_; uint32_t v___x_1998_; uint32_t v___x_1999_; uint32_t v___x_2000_; uint32_t v___x_2001_; uint32_t v_packed_2002_; uint32_t v___x_2003_; uint8_t v___x_2004_; 
v_val_1987_ = lean_ctor_get(v_alpha_1977_, 0);
v___x_1988_ = lean_uint32_add(v_al_1739_, v_o3_1979_);
v___x_1989_ = lean_uint32_to_uint64(v___x_1988_);
v___x_1990_ = lean_uint64_shift_right(v_word_1738_, v___x_1989_);
v___x_1991_ = lean_uint64_to_uint8(v___x_1990_);
v___x_1992_ = lean_uint8_to_usize(v___x_1991_);
v___x_1993_ = ((size_t)1ULL);
v_i_1994_ = lean_usize_shift_left(v___x_1992_, v___x_1993_);
v_a_1995_ = lean_byte_array_uget(v_val_1987_, v_i_1994_);
v___x_1996_ = lean_usize_add(v_i_1994_, v___x_1993_);
v_b_1997_ = lean_byte_array_uget(v_val_1987_, v___x_1996_);
v___x_1998_ = lean_uint8_to_uint32(v_a_1995_);
v___x_1999_ = lean_uint8_to_uint32(v_b_1997_);
v___x_2000_ = 8;
v___x_2001_ = lean_uint32_shift_left(v___x_1999_, v___x_2000_);
v_packed_2002_ = lean_uint32_add(v___x_1998_, v___x_2001_);
v___x_2003_ = 0;
v___x_2004_ = lean_uint32_dec_eq(v_packed_2002_, v___x_2003_);
if (v___x_2004_ == 0)
{
v___y_1906_ = v___y_1966_;
v___y_1907_ = v___y_1967_;
v___y_1908_ = v___y_1968_;
v___y_1909_ = v___y_1969_;
v___y_1910_ = v___y_1970_;
v___y_1911_ = v___y_1971_;
v___y_1912_ = v___y_1973_;
v___y_1913_ = v___y_1972_;
v___y_1914_ = v___y_1975_;
v___y_1915_ = v_o3_1979_;
v___y_1916_ = v_packed_2002_;
goto v___jp_1905_;
}
else
{
v___y_1906_ = v___y_1966_;
v___y_1907_ = v___y_1967_;
v___y_1908_ = v___y_1968_;
v___y_1909_ = v___y_1969_;
v___y_1910_ = v___y_1970_;
v___y_1911_ = v___y_1971_;
v___y_1912_ = v___y_1973_;
v___y_1913_ = v___y_1972_;
v___y_1914_ = v___y_1975_;
v___y_1915_ = v_o3_1979_;
v___y_1916_ = v___y_1969_;
goto v___jp_1905_;
}
}
}
else
{
lean_object* v_blue_2005_; lean_object* v_blue_2006_; uint32_t v___x_2007_; uint32_t v___x_2008_; lean_object* v___x_2009_; uint32_t v___x_2010_; lean_object* v___x_2011_; lean_object* v___x_2012_; 
v_blue_2005_ = lean_ctor_get(v___y_1973_, 2);
lean_inc_ref(v_blue_2005_);
lean_dec_ref(v___y_1973_);
v_blue_2006_ = lean_ctor_get(v___y_1970_, 2);
lean_inc(v_blue_2006_);
lean_dec_ref(v___y_1970_);
v___x_2007_ = 4;
v___x_2008_ = lean_uint32_shift_right(v___y_1971_, v___x_2007_);
v___x_2009_ = lean_uint32_to_nat(v___y_1974_);
v___x_2010_ = lean_uint32_shift_right(v___y_1966_, v___x_2007_);
v___x_2011_ = lean_uint32_to_nat(v___x_2010_);
w34_miss_blue++;
v___x_2012_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_firstAt___redArg(v_b_1732_, v_base_1737_, v_word_1738_, v___x_2009_, v_blue_2005_, v_blue_2006_);
lean_dec(v_blue_2006_);
lean_dec(v___x_2009_);
v___y_1944_ = v___y_1967_;
v___y_1945_ = v___y_1972_;
v_g_1946_ = v___x_2008_;
v_red_1947_ = v___x_2011_;
v_result_1948_ = v___x_2012_;
goto v___jp_1943_;
}
}
v___jp_2013_:
{
if (lean_obj_tag(v_result_2017_) == 0)
{
lean_object* v_a_2018_; lean_object* v___x_2020_; uint8_t v_isShared_2021_; uint8_t v_isSharedCheck_2025_; 
lean_dec(v___y_2015_);
lean_dec_ref(v___y_2014_);
lean_dec(v_pos_1743_);
lean_dec_ref(v_cache_1742_);
lean_dec_ref(v_pixels_1741_);
lean_dec(v_width_1735_);
lean_dec(v_n_1733_);
v_a_2018_ = lean_ctor_get(v_result_2017_, 0);
v_isSharedCheck_2025_ = !lean_is_exclusive(v_result_2017_);
if (v_isSharedCheck_2025_ == 0)
{
v___x_2020_ = v_result_2017_;
v_isShared_2021_ = v_isSharedCheck_2025_;
goto v_resetjp_2019_;
}
else
{
lean_inc(v_a_2018_);
lean_dec(v_result_2017_);
v___x_2020_ = lean_box(0);
v_isShared_2021_ = v_isSharedCheck_2025_;
goto v_resetjp_2019_;
}
v_resetjp_2019_:
{
lean_object* v___x_2023_; 
if (v_isShared_2021_ == 0)
{
v___x_2023_ = v___x_2020_;
goto v_reusejp_2022_;
}
else
{
lean_object* v_reuseFailAlloc_2024_; 
v_reuseFailAlloc_2024_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2024_, 0, v_a_2018_);
v___x_2023_ = v_reuseFailAlloc_2024_;
goto v_reusejp_2022_;
}
v_reusejp_2022_:
{
return v___x_2023_;
}
}
}
else
{
lean_object* v_a_2026_; lean_object* v_codes_2027_; lean_object* v_tables_2028_; lean_object* v_fst_2029_; lean_object* v_snd_2030_; lean_object* v_blue_2031_; lean_object* v_blue_2032_; lean_object* v___x_2033_; 
v_a_2026_ = lean_ctor_get(v_result_2017_, 0);
lean_inc(v_a_2026_);
lean_dec_ref_known(v_result_2017_, 1);
v_codes_2027_ = lean_ctor_get(v___y_2014_, 0);
v_tables_2028_ = lean_ctor_get(v___y_2014_, 1);
v_fst_2029_ = lean_ctor_get(v_a_2026_, 0);
lean_inc(v_fst_2029_);
v_snd_2030_ = lean_ctor_get(v_a_2026_, 1);
lean_inc(v_snd_2030_);
lean_dec(v_a_2026_);
v_blue_2031_ = lean_ctor_get(v_codes_2027_, 2);
v_blue_2032_ = lean_ctor_get(v_tables_2028_, 2);
lean_inc_ref(v_blue_2031_);
v___x_2033_ = lp_lean_x2dwebp_LeanWebP_WideSymbol_fresh___redArg(v_b_1732_, v_blue_2031_, v_blue_2032_, v_snd_2030_);
v___y_1944_ = v___y_2014_;
v___y_1945_ = v___y_2015_;
v_g_1946_ = v_g_2016_;
v_red_1947_ = v_fst_2029_;
v_result_1948_ = v___x_2033_;
goto v___jp_1943_;
}
}
v___jp_2034_:
{
uint8_t v___x_2044_; 
v___x_2044_ = lean_uint32_dec_eq(v___y_2043_, v___y_2037_);
if (v___x_2044_ == 0)
{
lean_object* v_blue_2045_; uint32_t v___x_2046_; uint32_t v_o2_2047_; 
v_blue_2045_ = lean_ctor_get(v___y_2038_, 2);
v___x_2046_ = lean_uint32_mod(v___y_2043_, v___y_2036_);
v_o2_2047_ = lean_uint32_add(v___y_2040_, v___x_2046_);
if (lean_obj_tag(v_blue_2045_) == 0)
{
lean_object* v_blue_2048_; 
v_blue_2048_ = lean_ctor_get(v___y_2041_, 2);
if (lean_obj_tag(v_blue_2048_) == 0)
{
lean_object* v_s_2049_; lean_object* v___x_2050_; uint8_t v___x_2051_; 
v_s_2049_ = lean_ctor_get(v_blue_2048_, 0);
v___x_2050_ = lean_unsigned_to_nat(268435456u);
v___x_2051_ = lean_nat_dec_lt(v_s_2049_, v___x_2050_);
if (v___x_2051_ == 0)
{
v___y_1966_ = v___y_2043_;
v___y_1967_ = v___y_2035_;
v___y_1968_ = v___y_2036_;
v___y_1969_ = v___y_2037_;
v___y_1970_ = v___y_2038_;
v___y_1971_ = v___y_2039_;
v___y_1972_ = v___y_2042_;
v___y_1973_ = v___y_2041_;
v___y_1974_ = v_o2_2047_;
v___y_1975_ = v___y_2037_;
goto v___jp_1965_;
}
else
{
uint32_t v___x_2052_; uint32_t v___x_2053_; uint32_t v___x_2054_; 
v___x_2052_ = lean_uint32_of_nat(v_s_2049_);
v___x_2053_ = 4;
v___x_2054_ = lean_uint32_shift_left(v___x_2052_, v___x_2053_);
v___y_1966_ = v___y_2043_;
v___y_1967_ = v___y_2035_;
v___y_1968_ = v___y_2036_;
v___y_1969_ = v___y_2037_;
v___y_1970_ = v___y_2038_;
v___y_1971_ = v___y_2039_;
v___y_1972_ = v___y_2042_;
v___y_1973_ = v___y_2041_;
v___y_1974_ = v_o2_2047_;
v___y_1975_ = v___x_2054_;
goto v___jp_1965_;
}
}
else
{
v___y_1966_ = v___y_2043_;
v___y_1967_ = v___y_2035_;
v___y_1968_ = v___y_2036_;
v___y_1969_ = v___y_2037_;
v___y_1970_ = v___y_2038_;
v___y_1971_ = v___y_2039_;
v___y_1972_ = v___y_2042_;
v___y_1973_ = v___y_2041_;
v___y_1974_ = v_o2_2047_;
v___y_1975_ = v___y_2037_;
goto v___jp_1965_;
}
}
else
{
lean_object* v_val_2055_; uint32_t v___x_2056_; uint64_t v___x_2057_; uint64_t v___x_2058_; uint8_t v___x_2059_; size_t v___x_2060_; size_t v___x_2061_; size_t v_i_2062_; uint8_t v_a_2063_; size_t v___x_2064_; uint8_t v_b_2065_; uint32_t v___x_2066_; uint32_t v___x_2067_; uint32_t v___x_2068_; uint32_t v___x_2069_; uint32_t v_packed_2070_; uint32_t v___x_2071_; uint8_t v___x_2072_; 
v_val_2055_ = lean_ctor_get(v_blue_2045_, 0);
v___x_2056_ = lean_uint32_add(v_al_1739_, v_o2_2047_);
v___x_2057_ = lean_uint32_to_uint64(v___x_2056_);
v___x_2058_ = lean_uint64_shift_right(v_word_1738_, v___x_2057_);
v___x_2059_ = lean_uint64_to_uint8(v___x_2058_);
v___x_2060_ = lean_uint8_to_usize(v___x_2059_);
v___x_2061_ = ((size_t)1ULL);
v_i_2062_ = lean_usize_shift_left(v___x_2060_, v___x_2061_);
v_a_2063_ = lean_byte_array_uget(v_val_2055_, v_i_2062_);
v___x_2064_ = lean_usize_add(v_i_2062_, v___x_2061_);
v_b_2065_ = lean_byte_array_uget(v_val_2055_, v___x_2064_);
v___x_2066_ = lean_uint8_to_uint32(v_a_2063_);
v___x_2067_ = lean_uint8_to_uint32(v_b_2065_);
v___x_2068_ = 8;
v___x_2069_ = lean_uint32_shift_left(v___x_2067_, v___x_2068_);
v_packed_2070_ = lean_uint32_add(v___x_2066_, v___x_2069_);
v___x_2071_ = 0;
v___x_2072_ = lean_uint32_dec_eq(v_packed_2070_, v___x_2071_);
if (v___x_2072_ == 0)
{
v___y_1966_ = v___y_2043_;
v___y_1967_ = v___y_2035_;
v___y_1968_ = v___y_2036_;
v___y_1969_ = v___y_2037_;
v___y_1970_ = v___y_2038_;
v___y_1971_ = v___y_2039_;
v___y_1972_ = v___y_2042_;
v___y_1973_ = v___y_2041_;
v___y_1974_ = v_o2_2047_;
v___y_1975_ = v_packed_2070_;
goto v___jp_1965_;
}
else
{
v___y_1966_ = v___y_2043_;
v___y_1967_ = v___y_2035_;
v___y_1968_ = v___y_2036_;
v___y_1969_ = v___y_2037_;
v___y_1970_ = v___y_2038_;
v___y_1971_ = v___y_2039_;
v___y_1972_ = v___y_2042_;
v___y_1973_ = v___y_2041_;
v___y_1974_ = v_o2_2047_;
v___y_1975_ = v___y_2037_;
goto v___jp_1965_;
}
}
}
else
{
lean_object* v_red_2073_; lean_object* v_red_2074_; lean_object* v___x_2075_; uint32_t v___x_2076_; uint32_t v___x_2077_; lean_object* v___x_2078_; 
v_red_2073_ = lean_ctor_get(v___y_2041_, 1);
lean_inc_ref(v_red_2073_);
lean_dec_ref(v___y_2041_);
v_red_2074_ = lean_ctor_get(v___y_2038_, 1);
lean_inc(v_red_2074_);
lean_dec_ref(v___y_2038_);
v___x_2075_ = lean_uint32_to_nat(v___y_2040_);
v___x_2076_ = 4;
v___x_2077_ = lean_uint32_shift_right(v___y_2039_, v___x_2076_);
w34_miss_red++;
v___x_2078_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_firstAt___redArg(v_b_1732_, v_base_1737_, v_word_1738_, v___x_2075_, v_red_2073_, v_red_2074_);
lean_dec(v_red_2074_);
lean_dec(v___x_2075_);
v___y_2014_ = v___y_2035_;
v___y_2015_ = v___y_2042_;
v_g_2016_ = v___x_2077_;
v_result_2017_ = v___x_2078_;
goto v___jp_2013_;
}
}
v___jp_2079_:
{
uint32_t v___x_2085_; uint8_t v___x_2086_; 
v___x_2085_ = 65535;
v___x_2086_ = lean_uint32_dec_eq(v___y_2084_, v___x_2085_);
if (v___x_2086_ == 0)
{
uint32_t v___x_2087_; uint32_t v___x_2088_; uint32_t v_o1_2089_; uint32_t v___x_2090_; uint8_t v___x_2091_; 
v___x_2087_ = 16;
v___x_2088_ = lean_uint32_mod(v___y_2084_, v___x_2087_);
v_o1_2089_ = lean_uint32_add(v_used_1740_, v___x_2088_);
v___x_2090_ = 4096;
v___x_2091_ = lean_uint32_dec_lt(v___y_2084_, v___x_2090_);
if (v___x_2091_ == 0)
{
uint32_t v___x_2092_; uint32_t v_sym_2093_; uint32_t v___x_2094_; uint8_t v___x_2095_; 
lean_dec_ref(v___y_2083_);
lean_dec_ref(v___y_2081_);
v___x_2092_ = 4;
v_sym_2093_ = lean_uint32_shift_right(v___y_2084_, v___x_2092_);
v___x_2094_ = 280;
v___x_2095_ = lean_uint32_dec_le(v___x_2094_, v_sym_2093_);
if (v___x_2095_ == 0)
{
lean_object* v___x_2096_; lean_object* v___x_2097_; lean_object* v___x_2098_; lean_object* v___x_2099_; lean_object* v___x_2100_; 
v___x_2096_ = lean_uint32_to_nat(v_o1_2089_);
v___x_2097_ = lean_uint32_to_nat(v_sym_2093_);
v___x_2098_ = lean_unsigned_to_nat(256u);
v___x_2099_ = lean_nat_sub(v___x_2097_, v___x_2098_);
lean_dec(v___x_2097_);
v___x_2100_ = lp_lean_x2dwebp_LeanWebP_Lookup8_advance___redArg(v_base_1737_, v___x_2096_);
lean_dec(v___x_2096_);
v___y_1832_ = v___y_2080_;
v___y_1833_ = v___y_2082_;
v_sym_1834_ = v___x_2099_;
v_r_u2081_1835_ = v___x_2100_;
goto v___jp_1831_;
}
else
{
uint32_t v___x_2101_; lean_object* v_key_2102_; uint32_t v___x_2103_; 
v___x_2101_ = lean_uint32_sub(v_sym_2093_, v___x_2094_);
v_key_2102_ = lean_uint32_to_nat(v___x_2101_);
v___x_2103_ = lp_lean_x2dwebp_LeanWebP_ColorCache_lookup___redArg(v_cache_1742_, v_key_2102_);
lean_dec(v_key_2102_);
v___y_1750_ = v___y_2080_;
v___y_1751_ = v___y_2082_;
v_px_1752_ = v___x_2103_;
v_off_1753_ = v_o1_2089_;
w34_hit++; goto v___jp_1749_;
}
}
else
{
lean_object* v_red_2104_; 
v_red_2104_ = lean_ctor_get(v___y_2081_, 1);
if (lean_obj_tag(v_red_2104_) == 0)
{
lean_object* v_red_2105_; 
v_red_2105_ = lean_ctor_get(v___y_2083_, 1);
if (lean_obj_tag(v_red_2105_) == 0)
{
lean_object* v_s_2106_; lean_object* v___x_2107_; uint8_t v___x_2108_; 
v_s_2106_ = lean_ctor_get(v_red_2105_, 0);
v___x_2107_ = lean_unsigned_to_nat(268435456u);
v___x_2108_ = lean_nat_dec_lt(v_s_2106_, v___x_2107_);
if (v___x_2108_ == 0)
{
v___y_2035_ = v___y_2080_;
v___y_2036_ = v___x_2087_;
v___y_2037_ = v___x_2085_;
v___y_2038_ = v___y_2081_;
v___y_2039_ = v___y_2084_;
v___y_2040_ = v_o1_2089_;
v___y_2041_ = v___y_2083_;
v___y_2042_ = v___y_2082_;
v___y_2043_ = v___x_2085_;
goto v___jp_2034_;
}
else
{
uint32_t v___x_2109_; uint32_t v___x_2110_; uint32_t v___x_2111_; 
v___x_2109_ = lean_uint32_of_nat(v_s_2106_);
v___x_2110_ = 4;
v___x_2111_ = lean_uint32_shift_left(v___x_2109_, v___x_2110_);
v___y_2035_ = v___y_2080_;
v___y_2036_ = v___x_2087_;
v___y_2037_ = v___x_2085_;
v___y_2038_ = v___y_2081_;
v___y_2039_ = v___y_2084_;
v___y_2040_ = v_o1_2089_;
v___y_2041_ = v___y_2083_;
v___y_2042_ = v___y_2082_;
v___y_2043_ = v___x_2111_;
goto v___jp_2034_;
}
}
else
{
v___y_2035_ = v___y_2080_;
v___y_2036_ = v___x_2087_;
v___y_2037_ = v___x_2085_;
v___y_2038_ = v___y_2081_;
v___y_2039_ = v___y_2084_;
v___y_2040_ = v_o1_2089_;
v___y_2041_ = v___y_2083_;
v___y_2042_ = v___y_2082_;
v___y_2043_ = v___x_2085_;
goto v___jp_2034_;
}
}
else
{
lean_object* v_val_2112_; uint32_t v___x_2113_; uint64_t v___x_2114_; uint64_t v___x_2115_; uint8_t v___x_2116_; size_t v___x_2117_; size_t v___x_2118_; size_t v_i_2119_; uint8_t v_a_2120_; size_t v___x_2121_; uint8_t v_b_2122_; uint32_t v___x_2123_; uint32_t v___x_2124_; uint32_t v___x_2125_; uint32_t v___x_2126_; uint32_t v_packed_2127_; uint32_t v___x_2128_; uint8_t v___x_2129_; 
v_val_2112_ = lean_ctor_get(v_red_2104_, 0);
v___x_2113_ = lean_uint32_add(v_al_1739_, v_o1_2089_);
v___x_2114_ = lean_uint32_to_uint64(v___x_2113_);
v___x_2115_ = lean_uint64_shift_right(v_word_1738_, v___x_2114_);
v___x_2116_ = lean_uint64_to_uint8(v___x_2115_);
v___x_2117_ = lean_uint8_to_usize(v___x_2116_);
v___x_2118_ = ((size_t)1ULL);
v_i_2119_ = lean_usize_shift_left(v___x_2117_, v___x_2118_);
v_a_2120_ = lean_byte_array_uget(v_val_2112_, v_i_2119_);
v___x_2121_ = lean_usize_add(v_i_2119_, v___x_2118_);
v_b_2122_ = lean_byte_array_uget(v_val_2112_, v___x_2121_);
v___x_2123_ = lean_uint8_to_uint32(v_a_2120_);
v___x_2124_ = lean_uint8_to_uint32(v_b_2122_);
v___x_2125_ = 8;
v___x_2126_ = lean_uint32_shift_left(v___x_2124_, v___x_2125_);
v_packed_2127_ = lean_uint32_add(v___x_2123_, v___x_2126_);
v___x_2128_ = 0;
v___x_2129_ = lean_uint32_dec_eq(v_packed_2127_, v___x_2128_);
if (v___x_2129_ == 0)
{
v___y_2035_ = v___y_2080_;
v___y_2036_ = v___x_2087_;
v___y_2037_ = v___x_2085_;
v___y_2038_ = v___y_2081_;
v___y_2039_ = v___y_2084_;
v___y_2040_ = v_o1_2089_;
v___y_2041_ = v___y_2083_;
v___y_2042_ = v___y_2082_;
v___y_2043_ = v_packed_2127_;
goto v___jp_2034_;
}
else
{
v___y_2035_ = v___y_2080_;
v___y_2036_ = v___x_2087_;
v___y_2037_ = v___x_2085_;
v___y_2038_ = v___y_2081_;
v___y_2039_ = v___y_2084_;
v___y_2040_ = v_o1_2089_;
v___y_2041_ = v___y_2083_;
v___y_2042_ = v___y_2082_;
v___y_2043_ = v___x_2085_;
goto v___jp_2034_;
}
}
}
}
else
{
lean_object* v_green_2130_; lean_object* v_red_2131_; lean_object* v_green_2132_; lean_object* v_red_2133_; lean_object* v___x_2134_; lean_object* v___x_2135_; 
v_green_2130_ = lean_ctor_get(v___y_2083_, 0);
lean_inc_ref(v_green_2130_);
v_red_2131_ = lean_ctor_get(v___y_2083_, 1);
lean_inc_ref(v_red_2131_);
lean_dec_ref(v___y_2083_);
v_green_2132_ = lean_ctor_get(v___y_2081_, 0);
lean_inc(v_green_2132_);
v_red_2133_ = lean_ctor_get(v___y_2081_, 1);
lean_inc(v_red_2133_);
lean_dec_ref(v___y_2081_);
v___x_2134_ = lean_uint32_to_nat(v_used_1740_);
w34_miss_green++;
v___x_2135_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_firstAt___redArg(v_b_1732_, v_base_1737_, v_word_1738_, v___x_2134_, v_green_2130_, v_green_2132_);
lean_dec(v_green_2132_);
lean_dec(v___x_2134_);
if (lean_obj_tag(v___x_2135_) == 0)
{
lean_object* v_a_2136_; lean_object* v___x_2138_; uint8_t v_isShared_2139_; uint8_t v_isSharedCheck_2143_; 
lean_dec(v_red_2133_);
lean_dec_ref(v_red_2131_);
lean_dec(v___y_2082_);
lean_dec_ref(v___y_2080_);
lean_dec(v_pos_1743_);
lean_dec_ref(v_cache_1742_);
lean_dec_ref(v_pixels_1741_);
lean_dec(v_width_1735_);
lean_dec(v_n_1733_);
v_a_2136_ = lean_ctor_get(v___x_2135_, 0);
v_isSharedCheck_2143_ = !lean_is_exclusive(v___x_2135_);
if (v_isSharedCheck_2143_ == 0)
{
v___x_2138_ = v___x_2135_;
v_isShared_2139_ = v_isSharedCheck_2143_;
goto v_resetjp_2137_;
}
else
{
lean_inc(v_a_2136_);
lean_dec(v___x_2135_);
v___x_2138_ = lean_box(0);
v_isShared_2139_ = v_isSharedCheck_2143_;
goto v_resetjp_2137_;
}
v_resetjp_2137_:
{
lean_object* v___x_2141_; 
if (v_isShared_2139_ == 0)
{
v___x_2141_ = v___x_2138_;
goto v_reusejp_2140_;
}
else
{
lean_object* v_reuseFailAlloc_2142_; 
v_reuseFailAlloc_2142_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2142_, 0, v_a_2136_);
v___x_2141_ = v_reuseFailAlloc_2142_;
goto v_reusejp_2140_;
}
v_reusejp_2140_:
{
return v___x_2141_;
}
}
}
else
{
lean_object* v_a_2144_; lean_object* v_fst_2145_; lean_object* v_snd_2146_; lean_object* v___x_2147_; 
v_a_2144_ = lean_ctor_get(v___x_2135_, 0);
lean_inc(v_a_2144_);
lean_dec_ref_known(v___x_2135_, 1);
v_fst_2145_ = lean_ctor_get(v_a_2144_, 0);
lean_inc(v_fst_2145_);
v_snd_2146_ = lean_ctor_get(v_a_2144_, 1);
lean_inc(v_snd_2146_);
lean_dec(v_a_2144_);
v___x_2147_ = lp_lean_x2dwebp_LeanWebP_classifyGreen___redArg(v_fst_2145_);
lean_dec(v_fst_2145_);
switch(lean_obj_tag(v___x_2147_))
{
case 0:
{
uint32_t v_green_2148_; lean_object* v___x_2149_; 
v_green_2148_ = lean_ctor_get_uint32(v___x_2147_, 0);
lean_dec_ref_known(v___x_2147_, 0);
v___x_2149_ = lp_lean_x2dwebp_LeanWebP_WideSymbol_fresh___redArg(v_b_1732_, v_red_2131_, v_red_2133_, v_snd_2146_);
lean_dec(v_red_2133_);
v___y_2014_ = v___y_2080_;
v___y_2015_ = v___y_2082_;
v_g_2016_ = v_green_2148_;
v_result_2017_ = v___x_2149_;
goto v___jp_2013_;
}
case 1:
{
lean_object* v_sym_2150_; 
lean_dec(v_red_2133_);
lean_dec_ref(v_red_2131_);
v_sym_2150_ = lean_ctor_get(v___x_2147_, 0);
lean_inc(v_sym_2150_);
lean_dec_ref_known(v___x_2147_, 1);
v___y_1832_ = v___y_2080_;
v___y_1833_ = v___y_2082_;
v_sym_1834_ = v_sym_2150_;
v_r_u2081_1835_ = v_snd_2146_;
goto v___jp_1831_;
}
default: 
{
lean_object* v_key_2151_; uint32_t v_px_2152_; lean_object* v___x_2153_; lean_object* v___x_2154_; lean_object* v___x_2155_; lean_object* v___x_2156_; lean_object* v___x_2157_; 
lean_dec(v_red_2133_);
lean_dec_ref(v_red_2131_);
v_key_2151_ = lean_ctor_get(v___x_2147_, 0);
lean_inc(v_key_2151_);
lean_dec_ref_known(v___x_2147_, 1);
v_px_2152_ = lp_lean_x2dwebp_LeanWebP_ColorCache_lookup___redArg(v_cache_1742_, v_key_2151_);
lean_dec(v_key_2151_);
v___x_2153_ = lean_box_uint32(v_px_2152_);
v___x_2154_ = lean_array_fset(v_pixels_1741_, v_pos_1743_, v___x_2153_);
v___x_2155_ = lp_lean_x2dwebp_LeanWebP_Fast_ColorCache_insert(v_cs_1734_, v_cache_1742_, v_px_2152_);
v___x_2156_ = lean_unsigned_to_nat(1u);
v___x_2157_ = lean_nat_add(v_pos_1743_, v___x_2156_);
lean_dec(v_pos_1743_);
v___y_1761_ = v___y_2080_;
v___y_1762_ = v___y_2082_;
v_rr_1763_ = v_snd_2146_;
v_v_1764_ = v___x_2154_;
v_c_1765_ = v___x_2155_;
v_j_1766_ = v___x_2157_;
goto v___jp_1760_;
}
}
}
}
}
v___jp_2158_:
{
lean_object* v_tables_2161_; lean_object* v_green_2162_; 
v_tables_2161_ = lean_ctor_get(v_group_2159_, 1);
lean_inc_ref(v_tables_2161_);
v_green_2162_ = lean_ctor_get(v_tables_2161_, 0);
if (lean_obj_tag(v_green_2162_) == 0)
{
lean_object* v_codes_2163_; lean_object* v_green_2164_; 
v_codes_2163_ = lean_ctor_get(v_group_2159_, 0);
lean_inc_ref(v_codes_2163_);
v_green_2164_ = lean_ctor_get(v_codes_2163_, 0);
if (lean_obj_tag(v_green_2164_) == 0)
{
lean_object* v_s_2165_; lean_object* v___x_2166_; uint8_t v___x_2167_; 
v_s_2165_ = lean_ctor_get(v_green_2164_, 0);
v___x_2166_ = lean_unsigned_to_nat(268435456u);
v___x_2167_ = lean_nat_dec_lt(v_s_2165_, v___x_2166_);
if (v___x_2167_ == 0)
{
uint32_t v___x_2168_; 
v___x_2168_ = 65535;
v___y_2080_ = v_group_2159_;
v___y_2081_ = v_tables_2161_;
v___y_2082_ = v_bound_2160_;
v___y_2083_ = v_codes_2163_;
v___y_2084_ = v___x_2168_;
goto v___jp_2079_;
}
else
{
uint32_t v___x_2169_; uint32_t v___x_2170_; uint32_t v___x_2171_; 
v___x_2169_ = lean_uint32_of_nat(v_s_2165_);
v___x_2170_ = 4;
v___x_2171_ = lean_uint32_shift_left(v___x_2169_, v___x_2170_);
v___y_2080_ = v_group_2159_;
v___y_2081_ = v_tables_2161_;
v___y_2082_ = v_bound_2160_;
v___y_2083_ = v_codes_2163_;
v___y_2084_ = v___x_2171_;
goto v___jp_2079_;
}
}
else
{
uint32_t v___x_2172_; 
v___x_2172_ = 65535;
v___y_2080_ = v_group_2159_;
v___y_2081_ = v_tables_2161_;
v___y_2082_ = v_bound_2160_;
v___y_2083_ = v_codes_2163_;
v___y_2084_ = v___x_2172_;
goto v___jp_2079_;
}
}
else
{
lean_object* v_codes_2173_; lean_object* v_val_2174_; uint32_t v___x_2175_; uint64_t v___x_2176_; uint64_t v___x_2177_; uint8_t v___x_2178_; size_t v___x_2179_; size_t v___x_2180_; size_t v_i_2181_; uint8_t v_a_2182_; size_t v___x_2183_; uint8_t v_b_2184_; uint32_t v___x_2185_; uint32_t v___x_2186_; uint32_t v___x_2187_; uint32_t v___x_2188_; uint32_t v_packed_2189_; uint32_t v___x_2190_; uint8_t v___x_2191_; 
v_codes_2173_ = lean_ctor_get(v_group_2159_, 0);
lean_inc_ref(v_codes_2173_);
v_val_2174_ = lean_ctor_get(v_green_2162_, 0);
v___x_2175_ = lean_uint32_add(v_al_1739_, v_used_1740_);
v___x_2176_ = lean_uint32_to_uint64(v___x_2175_);
v___x_2177_ = lean_uint64_shift_right(v_word_1738_, v___x_2176_);
v___x_2178_ = lean_uint64_to_uint8(v___x_2177_);
v___x_2179_ = lean_uint8_to_usize(v___x_2178_);
v___x_2180_ = ((size_t)1ULL);
v_i_2181_ = lean_usize_shift_left(v___x_2179_, v___x_2180_);
v_a_2182_ = lean_byte_array_uget(v_val_2174_, v_i_2181_);
v___x_2183_ = lean_usize_add(v_i_2181_, v___x_2180_);
v_b_2184_ = lean_byte_array_uget(v_val_2174_, v___x_2183_);
v___x_2185_ = lean_uint8_to_uint32(v_a_2182_);
v___x_2186_ = lean_uint8_to_uint32(v_b_2184_);
v___x_2187_ = 8;
v___x_2188_ = lean_uint32_shift_left(v___x_2186_, v___x_2187_);
v_packed_2189_ = lean_uint32_add(v___x_2185_, v___x_2188_);
v___x_2190_ = 0;
v___x_2191_ = lean_uint32_dec_eq(v_packed_2189_, v___x_2190_);
if (v___x_2191_ == 0)
{
v___y_2080_ = v_group_2159_;
v___y_2081_ = v_tables_2161_;
v___y_2082_ = v_bound_2160_;
v___y_2083_ = v_codes_2173_;
v___y_2084_ = v_packed_2189_;
goto v___jp_2079_;
}
else
{
uint32_t v___x_2192_; 
v___x_2192_ = 65535;
v___y_2080_ = v_group_2159_;
v___y_2081_ = v_tables_2161_;
v___y_2082_ = v_bound_2160_;
v___y_2083_ = v_codes_2173_;
v___y_2084_ = v___x_2192_;
goto v___jp_2079_;
}
}
}
v___jp_2193_:
{
lean_object* v___x_2197_; lean_object* v___x_2198_; uint8_t v___x_2199_; 
v___x_2197_ = lean_nat_sub(v___y_2196_, v___y_2194_);
lean_dec(v___y_2194_);
lean_dec(v___y_2196_);
v___x_2198_ = lean_nat_add(v_pos_1743_, v___x_2197_);
lean_dec(v___x_2197_);
v___x_2199_ = lean_nat_dec_le(v_n_1733_, v___x_2198_);
if (v___x_2199_ == 0)
{
v_group_2159_ = v___y_2195_;
v_bound_2160_ = v___x_2198_;
goto v___jp_2158_;
}
else
{
lean_dec(v___x_2198_);
lean_inc(v_n_1733_);
v_group_2159_ = v___y_2195_;
v_bound_2160_ = v_n_1733_;
goto v___jp_2158_;
}
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___redArg___boxed(lean_object* v_b_2302_, lean_object* v_n_2303_, lean_object* v_cs_2304_, lean_object* v_width_2305_, lean_object* v_groups_2306_, lean_object* v_base_2307_, lean_object* v_word_2308_, lean_object* v_al_2309_, lean_object* v_used_2310_, lean_object* v_pixels_2311_, lean_object* v_cache_2312_, lean_object* v_pos_2313_, lean_object* v_side_2314_, lean_object* v_cached_2315_, lean_object* v_stop_2316_){
_start:
{
uint64_t v_word_boxed_2317_; uint32_t v_al_boxed_2318_; uint32_t v_used_boxed_2319_; lean_object* v_res_2320_; 
v_word_boxed_2317_ = lean_unbox_uint64(v_word_2308_);
lean_dec_ref(v_word_2308_);
v_al_boxed_2318_ = lean_unbox_uint32(v_al_2309_);
lean_dec(v_al_2309_);
v_used_boxed_2319_ = lean_unbox_uint32(v_used_2310_);
lean_dec(v_used_2310_);
v_res_2320_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___redArg(v_b_2302_, v_n_2303_, v_cs_2304_, v_width_2305_, v_groups_2306_, v_base_2307_, v_word_boxed_2317_, v_al_boxed_2318_, v_used_boxed_2319_, v_pixels_2311_, v_cache_2312_, v_pos_2313_, v_side_2314_, v_cached_2315_, v_stop_2316_);
lean_dec(v_side_2314_);
lean_dec_ref(v_groups_2306_);
lean_dec(v_cs_2304_);
lean_dec_ref(v_b_2302_);
return v_res_2320_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go(lean_object* v_b_2321_, lean_object* v_n_2322_, lean_object* v_cs_2323_, lean_object* v_lim_2324_, lean_object* v_width_2325_, lean_object* v_groups_2326_, lean_object* v_base_2327_, lean_object* v_room_2328_, uint64_t v_word_2329_, lean_object* v_hw_2330_, uint32_t v_al_2331_, lean_object* v_hal_2332_, uint32_t v_used_2333_, lean_object* v_hu_2334_, lean_object* v_pixels_2335_, lean_object* v_cache_2336_, lean_object* v_pos_2337_, lean_object* v_side_2338_, lean_object* v_hs_2339_, lean_object* v_cached_2340_, lean_object* v_stop_2341_, lean_object* v_valid_2342_){
_start:
{
lean_object* v___x_2343_; 
v___x_2343_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___redArg(v_b_2321_, v_n_2322_, v_cs_2323_, v_width_2325_, v_groups_2326_, v_base_2327_, v_word_2329_, v_al_2331_, v_used_2333_, v_pixels_2335_, v_cache_2336_, v_pos_2337_, v_side_2338_, v_cached_2340_, v_stop_2341_);
return v___x_2343_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___boxed(lean_object** _args){
lean_object* v_b_2344_ = _args[0];
lean_object* v_n_2345_ = _args[1];
lean_object* v_cs_2346_ = _args[2];
lean_object* v_lim_2347_ = _args[3];
lean_object* v_width_2348_ = _args[4];
lean_object* v_groups_2349_ = _args[5];
lean_object* v_base_2350_ = _args[6];
lean_object* v_room_2351_ = _args[7];
lean_object* v_word_2352_ = _args[8];
lean_object* v_hw_2353_ = _args[9];
lean_object* v_al_2354_ = _args[10];
lean_object* v_hal_2355_ = _args[11];
lean_object* v_used_2356_ = _args[12];
lean_object* v_hu_2357_ = _args[13];
lean_object* v_pixels_2358_ = _args[14];
lean_object* v_cache_2359_ = _args[15];
lean_object* v_pos_2360_ = _args[16];
lean_object* v_side_2361_ = _args[17];
lean_object* v_hs_2362_ = _args[18];
lean_object* v_cached_2363_ = _args[19];
lean_object* v_stop_2364_ = _args[20];
lean_object* v_valid_2365_ = _args[21];
_start:
{
uint64_t v_word_boxed_2366_; uint32_t v_al_boxed_2367_; uint32_t v_used_boxed_2368_; lean_object* v_res_2369_; 
v_word_boxed_2366_ = lean_unbox_uint64(v_word_2352_);
lean_dec_ref(v_word_2352_);
v_al_boxed_2367_ = lean_unbox_uint32(v_al_2354_);
lean_dec(v_al_2354_);
v_used_boxed_2368_ = lean_unbox_uint32(v_used_2356_);
lean_dec(v_used_2356_);
v_res_2369_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go(v_b_2344_, v_n_2345_, v_cs_2346_, v_lim_2347_, v_width_2348_, v_groups_2349_, v_base_2350_, v_room_2351_, v_word_boxed_2366_, v_hw_2353_, v_al_boxed_2367_, v_hal_2355_, v_used_boxed_2368_, v_hu_2357_, v_pixels_2358_, v_cache_2359_, v_pos_2360_, v_side_2361_, v_hs_2362_, v_cached_2363_, v_stop_2364_, v_valid_2365_);
lean_dec(v_side_2361_);
lean_dec_ref(v_groups_2349_);
lean_dec(v_lim_2347_);
lean_dec(v_cs_2346_);
lean_dec_ref(v_b_2344_);
return v_res_2369_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_run___redArg(lean_object* v_b_2370_, lean_object* v_n_2371_, lean_object* v_cs_2372_, lean_object* v_width_2373_, lean_object* v_groups_2374_, lean_object* v_r_2375_, lean_object* v_pixels_2376_, lean_object* v_cache_2377_, lean_object* v_pos_2378_){
_start:
{
lean_object* v_start_2379_; lean_object* v_limit_2380_; lean_object* v_pos_2381_; lean_object* v___x_2382_; lean_object* v___x_2383_; lean_object* v___x_2384_; lean_object* v___x_2385_; lean_object* v___x_2386_; lean_object* v___x_2387_; lean_object* v___x_2388_; uint8_t v___x_2389_; 
v_start_2379_ = lean_ctor_get(v_r_2375_, 0);
v_limit_2380_ = lean_ctor_get(v_r_2375_, 1);
v_pos_2381_ = lean_ctor_get(v_r_2375_, 2);
v___x_2382_ = lean_unsigned_to_nat(3u);
v___x_2383_ = lean_nat_shiftr(v_pos_2381_, v___x_2382_);
v___x_2384_ = lean_nat_add(v_start_2379_, v___x_2383_);
lean_dec(v___x_2383_);
v___x_2385_ = lean_unsigned_to_nat(7u);
v___x_2386_ = lean_nat_add(v___x_2384_, v___x_2385_);
v___x_2387_ = lean_unsigned_to_nat(1u);
v___x_2388_ = lean_nat_add(v___x_2386_, v___x_2387_);
v___x_2389_ = lean_nat_dec_le(v___x_2388_, v_limit_2380_);
lean_dec(v___x_2388_);
if (v___x_2389_ == 0)
{
lean_object* v___x_2390_; 
lean_dec(v___x_2386_);
lean_dec(v___x_2384_);
v___x_2390_ = lp_lean_x2dwebp_LeanWebP_Fast_MultiLookup_loop___redArg(v_b_2370_, v_n_2371_, v_cs_2372_, v_width_2373_, v_groups_2374_, v_r_2375_, v_pixels_2376_, v_cache_2377_, v_pos_2378_);
lean_dec(v_width_2373_);
lean_dec(v_n_2371_);
return v___x_2390_;
}
else
{
lean_object* v_groups_2391_; lean_object* v_precision_2392_; lean_object* v___x_2393_; uint8_t v___x_2394_; 
v_groups_2391_ = lean_ctor_get(v_groups_2374_, 0);
v_precision_2392_ = lean_ctor_get(v_groups_2374_, 2);
v___x_2393_ = lean_array_get_size(v_groups_2391_);
v___x_2394_ = lean_nat_dec_lt(v___x_2387_, v___x_2393_);
if (v___x_2394_ == 0)
{
lean_object* v___x_2395_; 
lean_dec(v___x_2386_);
lean_dec(v___x_2384_);
v___x_2395_ = lp_lean_x2dwebp_LeanWebP_Fast_MultiLookup_loop___redArg(v_b_2370_, v_n_2371_, v_cs_2372_, v_width_2373_, v_groups_2374_, v_r_2375_, v_pixels_2376_, v_cache_2377_, v_pos_2378_);
lean_dec(v_width_2373_);
lean_dec(v_n_2371_);
return v___x_2395_;
}
else
{
uint8_t v___x_2396_; lean_object* v___x_2397_; uint8_t v___x_2398_; lean_object* v___x_2399_; lean_object* v___x_2400_; uint8_t v___x_2401_; lean_object* v___x_2402_; uint8_t v___x_2403_; lean_object* v___x_2404_; lean_object* v___x_2405_; uint8_t v___x_2406_; lean_object* v___x_2407_; lean_object* v___x_2408_; uint8_t v___x_2409_; lean_object* v___x_2410_; lean_object* v___x_2411_; uint8_t v___x_2412_; uint8_t v___x_2413_; uint64_t v___x_2414_; uint64_t v___x_2415_; uint64_t v___x_2416_; uint64_t v___x_2417_; uint64_t v___x_2418_; uint64_t v___x_2419_; uint64_t v___x_2420_; uint64_t v___x_2421_; uint64_t v___x_2422_; uint64_t v___x_2423_; uint64_t v___x_2424_; uint64_t v___x_2425_; uint64_t v___x_2426_; uint64_t v___x_2427_; uint64_t v___x_2428_; uint64_t v___x_2429_; uint64_t v___x_2430_; uint64_t v___x_2431_; uint64_t v___x_2432_; uint64_t v___x_2433_; uint64_t v___x_2434_; uint64_t v___x_2435_; uint64_t v___x_2436_; uint64_t v___x_2437_; uint64_t v___x_2438_; uint64_t v___x_2439_; uint64_t v___x_2440_; uint64_t v___x_2441_; uint64_t v___x_2442_; lean_object* v___x_2443_; lean_object* v___x_2444_; uint32_t v___x_2445_; lean_object* v___x_2446_; uint32_t v___x_2447_; lean_object* v___x_2448_; lean_object* v___x_2449_; lean_object* v___x_2450_; 
v___x_2396_ = lean_byte_array_fget(v_b_2370_, v___x_2384_);
v___x_2397_ = lean_nat_add(v___x_2384_, v___x_2387_);
v___x_2398_ = lean_byte_array_fget(v_b_2370_, v___x_2397_);
lean_dec(v___x_2397_);
v___x_2399_ = lean_unsigned_to_nat(2u);
v___x_2400_ = lean_nat_add(v___x_2384_, v___x_2399_);
v___x_2401_ = lean_byte_array_fget(v_b_2370_, v___x_2400_);
lean_dec(v___x_2400_);
v___x_2402_ = lean_nat_add(v___x_2384_, v___x_2382_);
v___x_2403_ = lean_byte_array_fget(v_b_2370_, v___x_2402_);
lean_dec(v___x_2402_);
v___x_2404_ = lean_unsigned_to_nat(4u);
v___x_2405_ = lean_nat_add(v___x_2384_, v___x_2404_);
v___x_2406_ = lean_byte_array_fget(v_b_2370_, v___x_2405_);
lean_dec(v___x_2405_);
v___x_2407_ = lean_unsigned_to_nat(5u);
v___x_2408_ = lean_nat_add(v___x_2384_, v___x_2407_);
v___x_2409_ = lean_byte_array_fget(v_b_2370_, v___x_2408_);
lean_dec(v___x_2408_);
v___x_2410_ = lean_unsigned_to_nat(6u);
v___x_2411_ = lean_nat_add(v___x_2384_, v___x_2410_);
lean_dec(v___x_2384_);
v___x_2412_ = lean_byte_array_fget(v_b_2370_, v___x_2411_);
lean_dec(v___x_2411_);
v___x_2413_ = lean_byte_array_fget(v_b_2370_, v___x_2386_);
lean_dec(v___x_2386_);
v___x_2414_ = lean_uint8_to_uint64(v___x_2396_);
v___x_2415_ = lean_uint8_to_uint64(v___x_2398_);
v___x_2416_ = 8ULL;
v___x_2417_ = lean_uint64_shift_left(v___x_2415_, v___x_2416_);
v___x_2418_ = lean_uint64_lor(v___x_2414_, v___x_2417_);
v___x_2419_ = lean_uint8_to_uint64(v___x_2401_);
v___x_2420_ = 16ULL;
v___x_2421_ = lean_uint64_shift_left(v___x_2419_, v___x_2420_);
v___x_2422_ = lean_uint64_lor(v___x_2418_, v___x_2421_);
v___x_2423_ = lean_uint8_to_uint64(v___x_2403_);
v___x_2424_ = 24ULL;
v___x_2425_ = lean_uint64_shift_left(v___x_2423_, v___x_2424_);
v___x_2426_ = lean_uint64_lor(v___x_2422_, v___x_2425_);
v___x_2427_ = lean_uint8_to_uint64(v___x_2406_);
v___x_2428_ = 32ULL;
v___x_2429_ = lean_uint64_shift_left(v___x_2427_, v___x_2428_);
v___x_2430_ = lean_uint64_lor(v___x_2426_, v___x_2429_);
v___x_2431_ = lean_uint8_to_uint64(v___x_2409_);
v___x_2432_ = 40ULL;
v___x_2433_ = lean_uint64_shift_left(v___x_2431_, v___x_2432_);
v___x_2434_ = lean_uint64_lor(v___x_2430_, v___x_2433_);
v___x_2435_ = lean_uint8_to_uint64(v___x_2412_);
v___x_2436_ = 48ULL;
v___x_2437_ = lean_uint64_shift_left(v___x_2435_, v___x_2436_);
v___x_2438_ = lean_uint64_lor(v___x_2434_, v___x_2437_);
v___x_2439_ = lean_uint8_to_uint64(v___x_2413_);
v___x_2440_ = 56ULL;
v___x_2441_ = lean_uint64_shift_left(v___x_2439_, v___x_2440_);
v___x_2442_ = lean_uint64_lor(v___x_2438_, v___x_2441_);
v___x_2443_ = lean_unsigned_to_nat(8u);
v___x_2444_ = lean_nat_mod(v_pos_2381_, v___x_2443_);
v___x_2445_ = lean_uint32_of_nat(v___x_2444_);
lean_dec(v___x_2444_);
v___x_2446_ = lean_unsigned_to_nat(0u);
v___x_2447_ = 0;
v___x_2448_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_tileSide(v_precision_2392_);
v___x_2449_ = lean_array_fget_borrowed(v_groups_2391_, v___x_2446_);
lean_inc(v___x_2449_);
v___x_2450_ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___redArg(v_b_2370_, v_n_2371_, v_cs_2372_, v_width_2373_, v_groups_2374_, v_r_2375_, v___x_2442_, v___x_2445_, v___x_2447_, v_pixels_2376_, v_cache_2377_, v_pos_2378_, v___x_2448_, v___x_2449_, v___x_2446_);
lean_dec(v___x_2448_);
return v___x_2450_;
}
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_run___redArg___boxed(lean_object* v_b_2451_, lean_object* v_n_2452_, lean_object* v_cs_2453_, lean_object* v_width_2454_, lean_object* v_groups_2455_, lean_object* v_r_2456_, lean_object* v_pixels_2457_, lean_object* v_cache_2458_, lean_object* v_pos_2459_){
_start:
{
lean_object* v_res_2460_; 
v_res_2460_ = lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_run___redArg(v_b_2451_, v_n_2452_, v_cs_2453_, v_width_2454_, v_groups_2455_, v_r_2456_, v_pixels_2457_, v_cache_2458_, v_pos_2459_);
lean_dec_ref(v_groups_2455_);
lean_dec(v_cs_2453_);
lean_dec_ref(v_b_2451_);
return v_res_2460_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_run(lean_object* v_b_2461_, lean_object* v_n_2462_, lean_object* v_cs_2463_, lean_object* v_lim_2464_, lean_object* v_width_2465_, lean_object* v_groups_2466_, lean_object* v_r_2467_, lean_object* v_pixels_2468_, lean_object* v_cache_2469_, lean_object* v_pos_2470_){
_start:
{
lean_object* v___x_2471_; 
v___x_2471_ = lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_run___redArg(v_b_2461_, v_n_2462_, v_cs_2463_, v_width_2465_, v_groups_2466_, v_r_2467_, v_pixels_2468_, v_cache_2469_, v_pos_2470_);
return v___x_2471_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_run___boxed(lean_object* v_b_2472_, lean_object* v_n_2473_, lean_object* v_cs_2474_, lean_object* v_lim_2475_, lean_object* v_width_2476_, lean_object* v_groups_2477_, lean_object* v_r_2478_, lean_object* v_pixels_2479_, lean_object* v_cache_2480_, lean_object* v_pos_2481_){
_start:
{
lean_object* v_res_2482_; 
v_res_2482_ = lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_run(v_b_2472_, v_n_2473_, v_cs_2474_, v_lim_2475_, v_width_2476_, v_groups_2477_, v_r_2478_, v_pixels_2479_, v_cache_2480_, v_pos_2481_);
lean_dec_ref(v_groups_2477_);
lean_dec(v_lim_2475_);
lean_dec(v_cs_2474_);
lean_dec_ref(v_b_2472_);
return v_res_2482_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_MultiLookup_decodeWith___at___00LeanWebP_Fast_PreparedKernel_decodeAbsent_spec__0(lean_object* v_b_2483_, lean_object* v_n_2484_, lean_object* v_cs_2485_, lean_object* v_b_2486_, lean_object* v_n_2487_, lean_object* v_cs_2488_, lean_object* v_width_2489_, lean_object* v_sel_2490_, lean_object* v_r_2491_, lean_object* v_pixels_2492_, lean_object* v_cache_2493_, lean_object* v_pos_2494_){
_start:
{
lean_object* v___x_2495_; uint8_t v___x_2496_; 
v___x_2495_ = lean_unsigned_to_nat(0u);
v___x_2496_ = lean_nat_dec_eq(v_cs_2488_, v___x_2495_);
if (v___x_2496_ == 0)
{
lean_object* v___x_2497_; 
lean_dec(v_n_2484_);
v___x_2497_ = lp_lean_x2dwebp_LeanWebP_Fast_LookupPixels_decodeWith___at___00LeanWebP_Fast_LiteralBurst_decode_spec__0(v_b_2486_, v_n_2487_, v_cs_2488_, v_b_2486_, v_n_2487_, v_cs_2488_, v_width_2489_, v_sel_2490_, v_r_2491_, v_pixels_2492_, v_cache_2493_, v_pos_2494_);
lean_dec_ref(v_sel_2490_);
lean_dec(v_width_2489_);
return v___x_2497_;
}
else
{
lean_object* v_groups_2498_; lean_object* v_precision_2499_; uint8_t v___x_2500_; 
v_groups_2498_ = lean_ctor_get(v_sel_2490_, 0);
v_precision_2499_ = lean_ctor_get(v_sel_2490_, 2);
v___x_2500_ = lean_nat_dec_eq(v_precision_2499_, v___x_2495_);
if (v___x_2500_ == 0)
{
lean_object* v___x_2501_; lean_object* v___x_2502_; uint8_t v___x_2503_; 
v___x_2501_ = lean_unsigned_to_nat(2u);
v___x_2502_ = lean_array_get_size(v_groups_2498_);
v___x_2503_ = lean_nat_dec_le(v___x_2501_, v___x_2502_);
if (v___x_2503_ == 0)
{
lean_object* v___x_2504_; 
lean_dec(v_n_2484_);
v___x_2504_ = lp_lean_x2dwebp_LeanWebP_Fast_LookupPixels_decodeWith___at___00LeanWebP_Fast_LiteralBurst_decode_spec__0(v_b_2486_, v_n_2487_, v_cs_2488_, v_b_2486_, v_n_2487_, v_cs_2488_, v_width_2489_, v_sel_2490_, v_r_2491_, v_pixels_2492_, v_cache_2493_, v_pos_2494_);
lean_dec_ref(v_sel_2490_);
lean_dec(v_width_2489_);
return v___x_2504_;
}
else
{
lean_object* v___x_2505_; uint8_t v___x_2506_; 
v___x_2505_ = lean_unsigned_to_nat(16u);
v___x_2506_ = lean_nat_dec_le(v___x_2502_, v___x_2505_);
if (v___x_2506_ == 0)
{
lean_object* v___x_2507_; 
lean_dec(v_n_2484_);
v___x_2507_ = lp_lean_x2dwebp_LeanWebP_Fast_LookupPixels_decodeWith___at___00LeanWebP_Fast_LiteralBurst_decode_spec__0(v_b_2486_, v_n_2487_, v_cs_2488_, v_b_2486_, v_n_2487_, v_cs_2488_, v_width_2489_, v_sel_2490_, v_r_2491_, v_pixels_2492_, v_cache_2493_, v_pos_2494_);
lean_dec_ref(v_sel_2490_);
lean_dec(v_width_2489_);
return v___x_2507_;
}
else
{
lean_object* v___x_2508_; lean_object* v___x_2509_; uint8_t v___x_2510_; 
v___x_2508_ = lean_unsigned_to_nat(2048u);
v___x_2509_ = lean_nat_mul(v___x_2508_, v___x_2502_);
v___x_2510_ = lean_nat_dec_le(v___x_2509_, v_n_2487_);
lean_dec(v___x_2509_);
if (v___x_2510_ == 0)
{
lean_object* v___x_2511_; 
lean_dec(v_n_2484_);
v___x_2511_ = lp_lean_x2dwebp_LeanWebP_Fast_LookupPixels_decodeWith___at___00LeanWebP_Fast_LiteralBurst_decode_spec__0(v_b_2486_, v_n_2487_, v_cs_2488_, v_b_2486_, v_n_2487_, v_cs_2488_, v_width_2489_, v_sel_2490_, v_r_2491_, v_pixels_2492_, v_cache_2493_, v_pos_2494_);
lean_dec_ref(v_sel_2490_);
lean_dec(v_width_2489_);
return v___x_2511_;
}
else
{
lean_object* v___x_2512_; lean_object* v___x_2513_; lean_object* v___x_2514_; uint8_t v___x_2515_; 
v___x_2512_ = lean_unsigned_to_nat(10240u);
v___x_2513_ = lean_nat_mul(v___x_2512_, v___x_2502_);
v___x_2514_ = lp_lean_x2dwebp_LeanWebP_BitReader_bitsRemaining___redArg(v_r_2491_);
v___x_2515_ = lean_nat_dec_le(v___x_2513_, v___x_2514_);
lean_dec(v___x_2514_);
lean_dec(v___x_2513_);
if (v___x_2515_ == 0)
{
lean_object* v___x_2516_; 
lean_dec(v_n_2484_);
v___x_2516_ = lp_lean_x2dwebp_LeanWebP_Fast_LookupPixels_decodeWith___at___00LeanWebP_Fast_LiteralBurst_decode_spec__0(v_b_2486_, v_n_2487_, v_cs_2488_, v_b_2486_, v_n_2487_, v_cs_2488_, v_width_2489_, v_sel_2490_, v_r_2491_, v_pixels_2492_, v_cache_2493_, v_pos_2494_);
lean_dec_ref(v_sel_2490_);
lean_dec(v_width_2489_);
return v___x_2516_;
}
else
{
lean_object* v___x_2517_; lean_object* v___x_2518_; 
v___x_2517_ = lp_lean_x2dwebp_LeanWebP_Fast_MultiLookup_prepareWith___at___00LeanWebP_Fast_MultiLookup_prepare_spec__0___redArg(v_cs_2488_, v_cs_2488_, v_sel_2490_);
v___x_2518_ = lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_run___redArg(v_b_2483_, v_n_2484_, v_cs_2485_, v_width_2489_, v___x_2517_, v_r_2491_, v_pixels_2492_, v_cache_2493_, v_pos_2494_);
lean_dec_ref(v___x_2517_);
return v___x_2518_;
}
}
}
}
}
else
{
lean_object* v___x_2519_; 
lean_dec(v_n_2484_);
v___x_2519_ = lp_lean_x2dwebp_LeanWebP_Fast_LookupPixels_decodeWith___at___00LeanWebP_Fast_LiteralBurst_decode_spec__0(v_b_2486_, v_n_2487_, v_cs_2488_, v_b_2486_, v_n_2487_, v_cs_2488_, v_width_2489_, v_sel_2490_, v_r_2491_, v_pixels_2492_, v_cache_2493_, v_pos_2494_);
lean_dec_ref(v_sel_2490_);
lean_dec(v_width_2489_);
return v___x_2519_;
}
}
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_MultiLookup_decodeWith___at___00LeanWebP_Fast_PreparedKernel_decodeAbsent_spec__0___boxed(lean_object* v_b_2520_, lean_object* v_n_2521_, lean_object* v_cs_2522_, lean_object* v_b_2523_, lean_object* v_n_2524_, lean_object* v_cs_2525_, lean_object* v_width_2526_, lean_object* v_sel_2527_, lean_object* v_r_2528_, lean_object* v_pixels_2529_, lean_object* v_cache_2530_, lean_object* v_pos_2531_){
_start:
{
lean_object* v_res_2532_; 
v_res_2532_ = lp_lean_x2dwebp_LeanWebP_Fast_MultiLookup_decodeWith___at___00LeanWebP_Fast_PreparedKernel_decodeAbsent_spec__0(v_b_2520_, v_n_2521_, v_cs_2522_, v_b_2523_, v_n_2524_, v_cs_2525_, v_width_2526_, v_sel_2527_, v_r_2528_, v_pixels_2529_, v_cache_2530_, v_pos_2531_);
lean_dec(v_cs_2525_);
lean_dec(v_n_2524_);
lean_dec_ref(v_b_2523_);
lean_dec(v_cs_2522_);
lean_dec_ref(v_b_2520_);
return v_res_2532_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_decodeAbsent(lean_object* v_b_2533_, lean_object* v_n_2534_, lean_object* v_cs_2535_, lean_object* v_width_2536_, lean_object* v_sel_2537_, lean_object* v_r_2538_, lean_object* v_pixels_2539_, lean_object* v_cache_2540_, lean_object* v_pos_2541_){
_start:
{
lean_object* v___x_2542_; 
lean_inc(v_n_2534_);
v___x_2542_ = lp_lean_x2dwebp_LeanWebP_Fast_MultiLookup_decodeWith___at___00LeanWebP_Fast_PreparedKernel_decodeAbsent_spec__0(v_b_2533_, v_n_2534_, v_cs_2535_, v_b_2533_, v_n_2534_, v_cs_2535_, v_width_2536_, v_sel_2537_, v_r_2538_, v_pixels_2539_, v_cache_2540_, v_pos_2541_);
lean_dec(v_n_2534_);
return v___x_2542_;
}
}
LEAN_EXPORT lean_object* lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_decodeAbsent___boxed(lean_object* v_b_2543_, lean_object* v_n_2544_, lean_object* v_cs_2545_, lean_object* v_width_2546_, lean_object* v_sel_2547_, lean_object* v_r_2548_, lean_object* v_pixels_2549_, lean_object* v_cache_2550_, lean_object* v_pos_2551_){
_start:
{
lean_object* v_res_2552_; 
v_res_2552_ = lp_lean_x2dwebp_LeanWebP_Fast_PreparedKernel_decodeAbsent(v_b_2543_, v_n_2544_, v_cs_2545_, v_width_2546_, v_sel_2547_, v_r_2548_, v_pixels_2549_, v_cache_2550_, v_pos_2551_);
lean_dec(v_cs_2545_);
lean_dec_ref(v_b_2543_);
return v_res_2552_;
}
}
lean_object* initialize_Init(uint8_t builtin);
lean_object* initialize_Init(uint8_t builtin);
lean_object* initialize_lean_x2dwebp_LeanWebP_Decoder_Fast_MultiLookup(uint8_t builtin);
lean_object* initialize_lean_x2dwebp_LeanWebP_Decoder_WideSymbol(uint8_t builtin);
void lean_initialize_runtime_module();
static bool _G_initialized = false;
LEAN_EXPORT lean_object* initialize_lean_x2dwebp_LeanWebP_Decoder_Fast_PreparedKernel(uint8_t builtin) {
lean_object * res;
if (_G_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_initialized = true;
lean_initialize_runtime_module();
res = initialize_Init(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Init(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_lean_x2dwebp_LeanWebP_Decoder_Fast_MultiLookup(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_lean_x2dwebp_LeanWebP_Decoder_WideSymbol(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
return lean_io_result_mk_ok(lean_box(0));
}
#ifdef __cplusplus
}
#endif
