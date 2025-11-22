#ifndef SECURE_BOOT_H
#define SECURE_BOOT_H

#include "../kernel.h"

#define BOOT_ROM_SIGNATURE 0x4150504C
#define SECURE_BOOT_ENABLED 1

typedef enum {
    BOOT_STATE_INIT,
    BOOT_STATE_ROM_CHECK,
    BOOT_STATE_KERNEL_VERIFY,
    BOOT_STATE_SECURE_ENCLAVE_INIT,
    BOOT_STATE_COMPLETE,
    BOOT_STATE_FAILED
} boot_state_t;

int secure_boot_init(void);
int secure_boot_verify_kernel(void);
int secure_boot_check_integrity(void);
boot_state_t secure_boot_get_state(void);

#endif

