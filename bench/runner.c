// Linux in-memory benchmark worker. Only this executable links native codec glue.
#include <lean/lean.h>
#include <webp/decode.h>
#include <inttypes.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

extern lean_object *initialize_lean_x2dwebp_Bench_Bindings(uint8_t);
extern lean_object *bench_decode_head(lean_object *);
extern lean_object *bench_decode_frozen(lean_object *);
extern size_t bench_width(lean_object *), bench_height(lean_object *);
extern uint32_t bench_pixel(lean_object *, size_t);

typedef struct {
    lean_object *bytes;
    uint8_t *data;
    size_t length;
} Input;

typedef struct {
    uint8_t *native;
    lean_object *result, *image;
    size_t width, height;
} Frame;

typedef lean_object *(*Decoder)(lean_object *);

static void die(const char *message) {
    fprintf(stderr, "%s\n", message);
    exit(1);
}

static Input preload(const char *path, Decoder decoder) {
    FILE *f = fopen(path, "rb");
    if (!f || fseek(f, 0, SEEK_END)) die("cannot open input");
    long n = ftell(f);
    if (n <= 0 || fseek(f, 0, SEEK_SET)) die("bad input size");
    Input input = {.length = (size_t)n};
    if (decoder) {
        input.bytes = lean_alloc_sarray(1, n, n);
        input.data = lean_sarray_cptr(input.bytes);
    } else {
        input.data = malloc(n);
    }
    if (!input.data || fread(input.data, 1, n, f) != (size_t)n) die("input read failed");
    fclose(f);
    return input;
}

static Frame decode(Decoder decoder, Input input) {
    Frame frame = {0};
    if (decoder) {
        lean_inc(input.bytes);
        frame.result = decoder(input.bytes);
        if (lean_obj_tag(frame.result) != 1) die("Lean decode refused timed input");
        frame.image = lean_ctor_get(frame.result, 0);
        lean_inc(frame.image);
        frame.width = bench_width(frame.image);
        lean_inc(frame.image);
        frame.height = bench_height(frame.image);
    } else {
        int width, height;
#if __BYTE_ORDER__ == __ORDER_LITTLE_ENDIAN__
        frame.native = WebPDecodeBGRA(input.data, input.length, &width, &height);
#elif __BYTE_ORDER__ == __ORDER_BIG_ENDIAN__
        frame.native = WebPDecodeARGB(input.data, input.length, &width, &height);
#else
#error Unknown host endianness
#endif
        if (!frame.native) die("libwebp decode refused timed input");
        frame.width = width;
        frame.height = height;
    }
    return frame;
}

static uint32_t pixel(Frame frame, size_t i) {
    if (frame.image) {
        lean_inc(frame.image);
        return bench_pixel(frame.image, i);
    }
    uint32_t word;
    memcpy(&word, frame.native + 4 * i, sizeof(word));
    return word;
}

static void release(Frame frame) {
    if (frame.image) lean_dec(frame.result);
    else WebPFree(frame.native);
}

static uint64_t nanos(void) {
    struct timespec now;
    if (clock_gettime(CLOCK_MONOTONIC, &now)) die("clock_gettime failed");
    return (uint64_t)now.tv_sec * 1000000000 + now.tv_nsec;
}

// VmHWM excludes a parent's pre-exec high-water mark on Linux.
static long peak_kib(void) {
    FILE *f = fopen("/proc/self/status", "r");
    char line[256];
    long peak = 0;
    while (f && fgets(line, sizeof(line), f))
        if (sscanf(line, "VmHWM: %ld kB", &peak) == 1) break;
    if (f) fclose(f);
    if (!peak) die("missing process RSS");
    return peak;
}

int main(int argc, char **argv) {
    if (argc != 4) die("usage: runner head|frozen|libwebp pixels|time input.webp");
    if (WebPGetDecoderVersion() != 0x010600) die("wrong linked libwebp version");
    Decoder decoder = NULL;
    if (!strcmp(argv[1], "head")) decoder = bench_decode_head;
    else if (!strcmp(argv[1], "frozen")) decoder = bench_decode_frozen;
    else if (strcmp(argv[1], "libwebp")) die("unknown engine");
    if (decoder) {
        lean_object *init = initialize_lean_x2dwebp_Bench_Bindings(1);
        if (lean_io_result_is_error(init)) die("Lean initialization failed");
        lean_dec(init);
        lean_io_mark_end_initialization();
    }
    Input inputs[2] = {preload(argv[3], decoder), preload(argv[3], decoder)};
    Frame warm = decode(decoder, inputs[0]);
    size_t count = warm.width * warm.height;
    if (!count) die("empty image");
    if (!strcmp(argv[2], "pixels")) {
        printf("P7\nWIDTH %zu\nHEIGHT %zu\nDEPTH 4\nMAXVAL 255\nTUPLTYPE RGB_ALPHA\nENDHDR\n",
               warm.width, warm.height);
        for (size_t i = 0; i < count; ++i) {
            uint32_t v = pixel(warm, i);
            uint8_t rgba[] = {v >> 16, v >> 8, v, v >> 24};
            if (fwrite(rgba, 1, 4, stdout) != 4) die("output failed");
        }
    } else if (strcmp(argv[2], "time")) die("unknown operation");
    release(warm);
    if (!strcmp(argv[2], "time")) {
        uint64_t reps, serial = 0;
        uint32_t sum = 0;
        while (scanf("%" SCNu64, &reps) == 1) {
            uint64_t start = nanos();
            for (uint64_t i = 0; i < reps; ++i, ++serial) {
                Frame frame = decode(decoder, inputs[serial & 1]);
                sum += pixel(frame, serial % count);
                release(frame);
            }
            uint64_t elapsed = nanos() - start;
            printf("%" PRIu64 " %" PRIu32 " %ld\n", elapsed, sum, peak_kib());
            fflush(stdout);
        }
    }
    for (int i = 0; i < 2; ++i) {
        if (decoder) lean_dec(inputs[i].bytes);
        else free(inputs[i].data);
    }
    return ferror(stdout) != 0;
}
