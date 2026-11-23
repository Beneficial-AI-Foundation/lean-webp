/* Fuzz target for the verified WebP lossless decoder.
 *
 * Dual-mode on purpose:
 *
 *  - Built with `-fsanitize=fuzzer` (on a toolchain that has libFuzzer, e.g.
 *    OSS-Fuzz), LLVMFuzzerTestOneInput is the entry point and libFuzzer drives
 *    it with coverage feedback.
 *
 *  - Built without it (the case here: the Lean toolchain ships no libFuzzer),
 *    the standalone driver below runs a coverage-blind persistent fuzzer: it
 *    loads a seed corpus, mutates it, and feeds the decoder in a tight loop,
 *    catching crashes (SIGSEGV/SIGABRT/...) and hangs (SIGALRM) with a signal
 *    handler that saves the offending input before exiting non-zero.
 *
 * The target is lean_webp_fuzz_decode, which runs the WHOLE decoder and discards
 * the pixels. A refusal and a successful decode are both fine; the fuzzer is
 * hunting for a crash, a hang, or runaway memory, which no return value conveys.
 *
 * Coverage-blind fuzzing is weaker than coverage-guided at reaching deep paths.
 * It is what the available tools allow, and the decoder being proved memory-safe
 * and terminating means the realistic findings here are in the trusted parts --
 * the FFI glue and the Lean runtime -- plus hangs and memory blow-ups that a
 * proof of termination does not bound in constant factors.
 */

#include <lean/lean.h>
#include <stdint.h>
#include <stddef.h>
#include <string.h>

extern uint8_t lean_webp_fuzz_decode(lean_object *bytes);
extern void lean_initialize_runtime_module(void);
extern lean_object *initialize_lean_x2dwebp_LeanWebP_FFI(uint8_t, lean_object *);

static int g_init = 0;

static void ensure_init(void) {
  if (g_init) return;
  lean_initialize_runtime_module();
  lean_object *r = initialize_lean_x2dwebp_LeanWebP_FFI(1, lean_io_mk_world());
  if (lean_io_result_is_ok(r)) lean_dec_ref(r);
  lean_io_mark_end_initialization();
  g_init = 1;
}

/* The one call under test. */
static void run_once(const uint8_t *data, size_t size) {
#ifdef FUZZ_SELFTEST
  /* Validates that the driver's fault detection works: build with
   * -DFUZZ_SELFTEST and the magic inputs below trip a crash and a hang. Not
   * compiled into the real fuzzer. */
  if (size == 4 && memcmp(data, "CRSH", 4) == 0) { abort(); }
  if (size == 4 && memcmp(data, "HANG", 4) == 0) { for (;;) {} }
#endif
  ensure_init();
  if (lean_alloc_sarray_would_overflow(1, size)) return;
  lean_object *arr = lean_alloc_sarray(1, size, size);
  if (size) memcpy(lean_sarray_cptr(arr), data, size);
  (void)lean_webp_fuzz_decode(arr);   /* consumes `arr` */
}

/* ---- libFuzzer entry (used only when built with -fsanitize=fuzzer) ---- */
int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size) {
  run_once(data, size);
  return 0;
}

/* ---- standalone persistent driver ---- */
#ifndef FUZZING_BUILD_MODE_UNSAFE_FOR_PRODUCTION

#include <stdio.h>
#include <stdlib.h>
#include <signal.h>
#include <setjmp.h>
#include <time.h>
#include <dirent.h>
#include <unistd.h>

#define MAX_INPUT (64 * 1024)   /* 64 KiB: larger than any test input here */
#define MAX_SEEDS 1024

static uint8_t  g_cur[MAX_INPUT];   /* the input being decoded right now */
static size_t   g_cur_len = 0;
static uint64_t g_iter = 0;
static const char *g_findings_dir = "tests/fuzz/findings";
static sigjmp_buf g_hang_jmp;

static void save_finding(const char *kind) {
  char path[512];
  snprintf(path, sizeof path, "%s/%s-%llu.webp", g_findings_dir, kind,
           (unsigned long long)g_iter);
  FILE *f = fopen(path, "wb");
  if (f) { fwrite(g_cur, 1, g_cur_len, f); fclose(f); }
  fprintf(stderr, "\n[%s] iteration %llu, %zu bytes, saved to %s\n",
          kind, (unsigned long long)g_iter, g_cur_len, path);
}

static void on_crash(int sig) {
  save_finding(sig == SIGSEGV ? "segv" : sig == SIGABRT ? "abort" : "signal");
  signal(sig, SIG_DFL);
  raise(sig);               /* let it die so the exit status reflects the crash */
}

static void on_hang(int sig) {
  (void)sig;
  siglongjmp(g_hang_jmp, 1);
}

/* xorshift: deterministic, so a seed reproduces a run. */
static uint64_t g_rng = 0x9e3779b97f4a7c15ULL;
static uint64_t rnd(void) {
  g_rng ^= g_rng << 13; g_rng ^= g_rng >> 7; g_rng ^= g_rng << 17;
  return g_rng;
}

static uint8_t *g_seeds[MAX_SEEDS];     /* each heap-allocated on load */
static size_t   g_seed_len[MAX_SEEDS];
static int      g_nseeds = 0;

static void load_dir(const char *dir) {
  DIR *d = opendir(dir);
  if (!d) return;
  struct dirent *e;
  while ((e = readdir(d)) && g_nseeds < MAX_SEEDS) {
    if (e->d_name[0] == '.') continue;
    char path[1024];
    snprintf(path, sizeof path, "%s/%s", dir, e->d_name);
    FILE *f = fopen(path, "rb");
    if (!f) continue;
    uint8_t *buf = (uint8_t *)malloc(MAX_INPUT);
    if (!buf) { fclose(f); break; }
    size_t n = fread(buf, 1, MAX_INPUT, f);
    fclose(f);
    g_seeds[g_nseeds] = buf;
    g_seed_len[g_nseeds] = n;
    g_nseeds++;
  }
  closedir(d);
}

/* Build the next input: a mutated copy of a random seed, or random bytes. */
static void make_input(void) {
  if (g_nseeds == 0 || (rnd() & 7) == 0) {
    g_cur_len = rnd() % 512;
    for (size_t i = 0; i < g_cur_len; i++) g_cur[i] = (uint8_t)rnd();
    return;
  }
  int s = rnd() % g_nseeds;
  g_cur_len = g_seed_len[s];
  memcpy(g_cur, g_seeds[s], g_cur_len);
  int muts = 1 + (rnd() % 16);
  for (int m = 0; m < muts && g_cur_len; m++) {
    switch (rnd() % 5) {
      case 0: g_cur[rnd() % g_cur_len] ^= (uint8_t)(1 << (rnd() % 8)); break;
      case 1: g_cur[rnd() % g_cur_len] = (uint8_t)rnd(); break;
      case 2: if (g_cur_len > 1) g_cur_len = 1 + rnd() % g_cur_len; break;   /* truncate */
      case 3: { size_t a = rnd() % g_cur_len, b = rnd() % g_cur_len;
                uint8_t t = g_cur[a]; g_cur[a] = g_cur[b]; g_cur[b] = t; } break;
      case 4: g_cur[rnd() % g_cur_len] += (uint8_t)(1 + rnd() % 4); break;
    }
  }
}

int main(int argc, char **argv) {
  unsigned budget_s = argc > 1 ? (unsigned)strtoul(argv[1], NULL, 10) : 60;
  unsigned hang_s   = argc > 2 ? (unsigned)strtoul(argv[2], NULL, 10) : 10;
  if (argc > 3) g_rng = strtoull(argv[3], NULL, 0);

  signal(SIGSEGV, on_crash);
  signal(SIGABRT, on_crash);
  signal(SIGBUS,  on_crash);
  signal(SIGFPE,  on_crash);
  signal(SIGALRM, on_hang);

  /* Seeds: the attack corpus and the sample files are the interesting shapes. */
  load_dir("tests/attacks");
  load_dir("tests/ffi/samples");
  load_dir("tests/fuzz/corpus");
  fprintf(stderr, "loaded %d seeds; fuzzing for %us (hang timeout %us)\n",
          g_nseeds, budget_s, hang_s);

  time_t start = time(NULL);
  time_t last_report = start;
  while ((unsigned)(time(NULL) - start) < budget_s) {
    make_input();
    g_iter++;
    if (sigsetjmp(g_hang_jmp, 1) == 0) {
      alarm(hang_s);
      run_once(g_cur, g_cur_len);
      alarm(0);
    } else {
      alarm(0);
      save_finding("hang");
      return 2;
    }
    time_t now = time(NULL);
    if (now - last_report >= 10) {
      double rate = (double)g_iter / (double)(now - start + 1);
      fprintf(stderr, "  %llu iterations, %.0f/s, %us elapsed\n",
              (unsigned long long)g_iter, rate, (unsigned)(now - start));
      last_report = now;
    }
  }
  fprintf(stderr, "done: %llu iterations, no crash, no hang\n",
          (unsigned long long)g_iter);
  return 0;
}
#endif
