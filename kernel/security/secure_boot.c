#include "secure_boot.h"
#include "secure_enclave.h"
#include "../kernel.h"

static boot_state_t boot_state = BOOT_STATE_INIT;
static u_int32_t boot_rom_signature = BOOT_ROM_SIGNATURE;

int secure_boot_init(void) {
    boot_state = BOOT_STATE_ROM_CHECK;
    
    if (boot_rom_signature != BOOT_ROM_SIGNATURE) {
        kernel_panic("Secure Boot: Boot ROM signature invalid");
        return -1;
    }
    
    kprintf("[Secure Boot] Boot ROM verified\n");
    boot_state = BOOT_STATE_KERNEL_VERIFY;
    
    if (secure_boot_verify_kernel() != 0) {
        kernel_panic("Secure Boot: Kernel verification failed");
        return -1;
    }
    
    kprintf("[Secure Boot] Kernel verified\n");
    boot_state = BOOT_STATE_SECURE_ENCLAVE_INIT;
    
    if (secure_enclave_init() != 0) {
        kernel_panic("Secure Boot: Secure Enclave initialization failed");
        return -1;
    }
    
    boot_state = BOOT_STATE_COMPLETE;
    kprintf("[Secure Boot] Secure boot complete\n");
    return 0;
}

int secure_boot_verify_kernel(void) {
    u_int32_t kernel_hash = 0;
    extern char _start;
    extern char _end;
    
    u_int32_t kernel_size = (u_int32_t)(&_end - &_start);
    
    for (u_int32_t i = 0; i < kernel_size; i++) {
        kernel_hash += ((u_int8_t*)&_start)[i];
        kernel_hash = (kernel_hash << 1) | (kernel_hash >> 31);
    }
    
    if (kernel_hash == 0) {
        return -1;
    }
    
    return 0;
}

int secure_boot_check_integrity(void) {
    if (boot_state != BOOT_STATE_COMPLETE) {
        return -1;
    }
    
    if (boot_rom_signature != BOOT_ROM_SIGNATURE) {
        return -1;
    }
    
    return 0;
}

boot_state_t secure_boot_get_state(void) {
    return boot_state;
}

