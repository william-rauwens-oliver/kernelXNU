#include "aslr.h"
#include "../kernel.h"

static bool aslr_enabled = false;
static u_int32_t aslr_seed = 0;

static u_int32_t aslr_prng(void) {
    aslr_seed = aslr_seed * 1103515245 + 12345;
    return (aslr_seed >> 16) & 0x7FFF;
}

void aslr_init(void) {
    aslr_seed = 0x12345678;
    aslr_enabled = ASLR_ENABLED;
    kprintf("[ASLR] Initialized\n");
}

u_int32_t aslr_get_random_offset(void) {
    if (!aslr_enabled) {
        return 0;
    }
    u_int32_t offset = aslr_prng() % ((ASLR_BASE_MAX - ASLR_BASE_MIN) / ASLR_ALIGNMENT);
    return offset * ASLR_ALIGNMENT;
}

u_int32_t aslr_randomize_base(void) {
    return ASLR_BASE_MIN + aslr_get_random_offset();
}

u_int32_t aslr_apply(u_int32_t base_address) {
    if (!aslr_enabled) {
        return base_address;
    }
    return base_address + aslr_get_random_offset();
}

bool aslr_is_enabled(void) {
    return aslr_enabled;
}

