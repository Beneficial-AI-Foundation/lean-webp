#include <stdint.h>
#include <stdio.h>
#include <time.h>
#include <stdlib.h>
static uint64_t events[7], per[80][7], selects[80], samples[7], slow_ns[7];
static void *groups[80];
static int selected=-1, active=0, ngrp=0, mode=-1, full_cost=-1, picked=-1, skipped[7];
static uint64_t begin, setup_begin, weight_ns[32], setup_ns[32], wn=0, sn=0;
static uint64_t stamp(void) {
    struct timespec tm; clock_gettime(CLOCK_MONOTONIC,&tm);
    return 1000000000ULL*tm.tv_sec+tm.tv_nsec;
}
void probestart(void) { active=1; selected=-1; }
void reject(int why) { skipped[why]++; active=0; }
void cost_begin(void) { begin=stamp(); }
void full(int k) { full_cost=k; }
void cost_end(int m,int weight) {
    if (wn<32) weight_ns[wn++]=stamp()-begin;
    mode=m; picked=weight;
}
void before_setup(void) { setup_begin=stamp(); }
void after_setup(void) { if (sn<32) setup_ns[sn++]=stamp()-setup_begin; }
void register_group(size_t i,void *p) {
    if (i>=80) abort();
    groups[i]=p; ngrp=i+1; selected=-1;
}
void choose(void *p) {
    if (!active) return;
    for (int i=0;i<ngrp;i++) if (groups[i]==p) { selected=i; selects[i]++; return; }
    abort();
}
void group_start(int i) { selected=i; }
void count(int event) {
    if (!active) return;
    events[event]++;
    if(selected>=0) per[selected][event]++;
}
uint64_t slow_start(int e) { return active && (events[e]%64==0) ? stamp() : 0; }
void slow_end(int e,uint64_t t) { if (t) { slow_ns[e]+=stamp()-t; samples[e]++; } }
static void arr(uint64_t *v,int n) {
    fputc('[',stderr); for (int i=0;i<n;i++) fprintf(stderr,"%s%lu",i?",":"",v[i]); fputc(']',stderr);
}
__attribute__((destructor)) static void save(void) {
    fprintf(stderr,"{\"full_cost\":%d,\"mode\":%d,\"selected_cost\":%d,\"weighted_scan_ns\":",full_cost,mode,picked);
    arr(weight_ns,wn);fprintf(stderr,",\"setup_ns\":");arr(setup_ns,sn);
    fprintf(stderr,",\"events\":");arr(events,7);fprintf(stderr,",\"slow_samples\":");arr(samples,7);
    fprintf(stderr,",\"slow_sample_ns\":");arr(slow_ns,7);fprintf(stderr,",\"bypass_reasons\":[");
    for(int i=0;i<7;i++) fprintf(stderr,"%s%d",i?",":"",skipped[i]);
    fprintf(stderr,"],\"per_group\":[");for(int i=0;i<ngrp;i++) {
        fprintf(stderr,"%s{\"id\":%d,\"selections\":%lu,\"events\":",i?",":"",i,selects[i]);arr(per[i],7);fputc('}',stderr);
    }
    fprintf(stderr,"]}\n");
}
