#include "pointer_auth.h"
#include "../kernel.h"

static bool pac_enabled = false;

static u_int32_t pac_compute_signature(void* ptr, u_int32_t context) {
    u_int32_t ptr_val = (u_int32_t)(u_int64_t)ptr;
    return (ptr_val ^ context ^ PAC_KEY_A) * PAC_KEY_B;
}

int pac_init(void) {
    pac_enabled = PAC_ENABLED;
    kprintf("[PAC] Pointer Authentication initialized\n");
    return 0;
}

pac_ptr_t pac_sign_pointer(void* ptr, u_int32_t context) {
    if (!pac_enabled) {
        return (pac_ptr_t)ptr;
    }
    
    u_int32_t signature = pac_compute_signature(ptr, context);
    u_int64_t signed_ptr = ((u_int64_t)(u_int32_t)ptr) | ((u_int64_t)signature << 32);
    return (pac_ptr_t)signed_ptr;
}

void* pac_auth_pointer(pac_ptr_t signed_ptr, u_int32_t context) {
    if (!pac_enabled) {
        return (void*)signed_ptr;
    }
    
    u_int32_t ptr_val = (u_int32_t)(signed_ptr & 0xFFFFFFFF);
    u_int32_t stored_sig = (u_int32_t)(signed_ptr >> 32);
    u_int32_t computed_sig = pac_compute_signature((void*)(u_int64_t)ptr_val, context);
    
    if (stored_sig != computed_sig) {
        kernel_panic("PAC: Pointer authentication failed");
        return NULL;
    }
    
    return (void*)(u_int64_t)ptr_val;
}

bool pac_verify_pointer(pac_ptr_t signed_ptr, u_int32_t context) {
    if (!pac_enabled) {
        return true;
    }
    
    u_int32_t ptr_val = (u_int32_t)(signed_ptr & 0xFFFFFFFF);
    u_int32_t stored_sig = (u_int32_t)(signed_ptr >> 32);
    u_int32_t computed_sig = pac_compute_signature((void*)(u_int64_t)ptr_val, context);
    
    return stored_sig == computed_sig;
}

bool pac_is_enabled(void) {
    return pac_enabled;
}

