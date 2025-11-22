#include "stack_canary.h"
#include "../kernel.h"

static u_int32_t master_canary = 0;

void stack_canary_init(void) {
    master_canary = CANARY_VALUE ^ 0x12345678;
    kprintf("[Stack Canary] Initialized\n");
}

u_int32_t stack_canary_generate(void) {
    return master_canary;
}

bool stack_canary_check(u_int32_t canary) {
    return canary == master_canary;
}

void stack_canary_set(u_int32_t* canary_ptr) {
    if (canary_ptr) {
        *canary_ptr = master_canary;
    }
}

bool stack_canary_verify(u_int32_t* canary_ptr) {
    if (!canary_ptr) {
        return false;
    }
    if (!stack_canary_check(*canary_ptr)) {
        kernel_panic("Stack canary corrupted - buffer overflow detected");
        return false;
    }
    return true;
}

