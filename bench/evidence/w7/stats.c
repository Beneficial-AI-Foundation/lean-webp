#include <stdint.h>
#include <stdlib.h>
#include <stdio.h>
#include <time.h>

static uint64_t counters[6], start_ns, setup_ns[64], samples;
static uint64_t now(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return (uint64_t)t.tv_sec * 1000000000 + t.tv_nsec;
}
static void *groups[16];
static int selected = -1;
static uint64_t per_group[16][6], selections[16];
void probe_register(size_t i, void *p) {
    if (i >= 16) abort();
    groups[i] = p;
    selected = -1;
}
void probe_select(void *p) {
    for (int i = 0; i < 16; i++) {
        if (groups[i] == p) {
            selected = i;
            ++selections[i];
            return;
        }
    }
    abort();
}
void probe_count(int event) {
    ++counters[event];
    if (event == 0) selected = -1;
    if (selected >= 0 && event >= 2) ++per_group[selected][event];
}
static uint64_t selector_start, selector_count, selector_ns[64];
void selector_begin(void) { selector_start = now(); }
void selector_end(void) {
    if (selector_count >= 64) abort();
    selector_ns[selector_count++] = now() - selector_start;
}
void probe_begin(void) { start_ns = now(); }
void probe_end(void) {
    uint64_t elapsed = now() - start_ns;
    if (samples < 64) setup_ns[samples++] = elapsed;
}
__attribute__((destructor)) static void write_stats(void) {
    fprintf(stderr, "{\"streams\":%lu,\"tables\":%lu,\"hits\":%lu,\"misses\":%lu,\"short_window\":%lu,\"no_table_symbols\":%lu,\"setup_ns\":[",
            counters[0], counters[1], counters[2], counters[3], counters[4], counters[5]);
    for (uint64_t i = 0; i < samples; i++) fprintf(stderr, "%s%lu", i ? "," : "", setup_ns[i]);
    fprintf(stderr, "],\"selector_setup_ns\":[");
    for (uint64_t i = 0; i < selector_count; i++)
        fprintf(stderr, "%s%lu", i ? "," : "", selector_ns[i]);
    fprintf(stderr, "],\"groups\":[");
    int seen = 0;
    for (int i=0; i<16; i++) {
        if (!selections[i]) continue;
        fprintf(stderr, "%s{\"id\":%d,\"selections\":%lu,\"hits\":%lu,\"misses\":%lu,\"short_window\":%lu,\"no_table_symbols\":%lu}",
                seen++ ? "," : "", i, selections[i], per_group[i][2], per_group[i][3], per_group[i][4], per_group[i][5]);
    }
    fprintf(stderr, "]}\n");
}
