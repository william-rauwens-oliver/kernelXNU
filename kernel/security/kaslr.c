#include "kaslr.h"
#include "../kernel.h"

static bool kaslr_enabled = false;
static u_int32_t kaslr_offset = 0;

static u_int32_t kaslr_prng(void) {
    static u_int32_t seed = 0xABCDEF00;
    seed = seed * 1664525 + 1013904223;
    return seed;
}

void kaslr_init(void) {
    if (KASLR_ENABLED) {
        kaslr_offset = KASLR_OFFSET_MIN + (kaslr_prng() % (KASLR_OFFSET_MAX - KASLR_OFFSET_MIN));
        kaslr_offset = kaslr_offset & ~0xFFF;
        kaslr_enabled = true;
        kprintf("[KASLR] Kernel ASLR initialized - offset: 0x%x\n", kaslr_offset);
    }
}

u_int32_t kaslr_get_offset(void) {
    return kaslr_offset;
}

u_int32_t kaslr_randomize_kernel_base(u_int32_t base) {
    if (!kaslr_enabled) {
        return base;
    }
    return base + kaslr_offset;
}

bool kaslr_is_enabled(void) {
    return kaslr_enabled;
}

