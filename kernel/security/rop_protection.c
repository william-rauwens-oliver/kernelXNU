#include "rop_protection.h"
#include "../kernel.h"

static bool rop_enabled = false;
static return_address_t return_addresses[MAX_RETURN_ADDRESSES];
static u_int32_t return_address_count = 0;

int rop_protection_init(void) {
    rop_enabled = ROP_PROTECTION_ENABLED;
    return_address_count = 0;
    kprintf("[ROP Protection] Initialized\n");
    return 0;
}

int rop_register_return_address(u_int32_t address) {
    if (!rop_enabled) {
        return 0;
    }
    
    if (return_address_count >= MAX_RETURN_ADDRESSES) {
        return -1;
    }
    
    return_addresses[return_address_count].address = address;
    return_addresses[return_address_count].signature = address ^ 0xDEADBEEF;
    return_addresses[return_address_count].valid = true;
    return_address_count++;
    
    return 0;
}

bool rop_verify_return_address(u_int32_t address) {
    if (!rop_enabled) {
        return true;
    }
    
    for (u_int32_t i = 0; i < return_address_count; i++) {
        if (return_addresses[i].address == address && return_addresses[i].valid) {
            return true;
        }
    }
    
    kernel_panic("ROP: Invalid return address detected");
    return false;
}

int rop_check_gadget(u_int32_t address) {
    if (!rop_enabled) {
        return 0;
    }
    
    u_int8_t* code = (u_int8_t*)address;
    
    if (code[0] == 0xC3 || code[0] == 0xCB) {
        kernel_panic("ROP: Suspicious gadget detected");
        return -1;
    }
    
    return 0;
}

bool rop_is_enabled(void) {
    return rop_enabled;
}

