#include "cfi.h"
#include "../kernel.h"

static bool cfi_enabled = false;
static cfi_target_t targets[MAX_CFI_TARGETS];
static u_int32_t target_count = 0;

int cfi_init(void) {
    cfi_enabled = CFI_ENABLED;
    target_count = 0;
    kprintf("[CFI] Control Flow Integrity initialized\n");
    return 0;
}

int cfi_register_target(u_int32_t address, u_int32_t signature) {
    if (!cfi_enabled) {
        return 0;
    }
    
    if (target_count >= MAX_CFI_TARGETS) {
        return -1;
    }
    
    targets[target_count].address = address;
    targets[target_count].signature = signature;
    targets[target_count].valid = true;
    target_count++;
    
    return 0;
}

bool cfi_verify_call(u_int32_t target_address) {
    if (!cfi_enabled) {
        return true;
    }
    
    for (u_int32_t i = 0; i < target_count; i++) {
        if (targets[i].address == target_address && targets[i].valid) {
            return true;
        }
    }
    
    kernel_panic("CFI: Invalid call target detected");
    return false;
}

bool cfi_verify_return(u_int32_t return_address) {
    if (!cfi_enabled) {
        return true;
    }
    
    for (u_int32_t i = 0; i < target_count; i++) {
        if (targets[i].address == return_address && targets[i].valid) {
            return true;
        }
    }
    
    return true;
}

int cfi_check_control_flow(u_int32_t from, u_int32_t to) {
    if (!cfi_verify_call(to)) {
        return -1;
    }
    return 0;
}

bool cfi_is_enabled(void) {
    return cfi_enabled;
}

