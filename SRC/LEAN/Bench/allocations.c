// Separately linked profile binary. Count external calls into two Lean allocation
// entry points during one public decode. Allocator-internal calls are excluded.
#include <lean/lean.h>
#include <inttypes.h>
#include <stdio.h>

extern lean_object *__real_lean_alloc_small_object_core(unsigned);
extern lean_object *__real_lean_alloc_object(size_t);
extern lean_object *__real_bench_decode_head(lean_object *);
static uint64_t calls, requested;
lean_object *__wrap_lean_alloc_small_object_core(unsigned n) {
    ++calls;
    requested += n;
    return __real_lean_alloc_small_object_core(n);
}
lean_object *__wrap_lean_alloc_object(size_t n) {
    ++calls;
    requested += n;
    return __real_lean_alloc_object(n);
}
lean_object *__wrap_bench_decode_head(lean_object *bytes) {
    calls = requested = 0;
    lean_object *result = __real_bench_decode_head(bytes);
    printf("%" PRIu64 " %" PRIu64 "\n", calls, requested);
    return result;
}
