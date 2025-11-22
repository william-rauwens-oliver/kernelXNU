#ifndef CFI_H
#define CFI_H

#include "../kernel.h"

#define CFI_ENABLED 1
#define MAX_CFI_TARGETS 512

typedef struct cfi_target {
    u_int32_t address;
    u_int32_t signature;
    bool valid;
} cfi_target_t;

int cfi_init(void);
int cfi_register_target(u_int32_t address, u_int32_t signature);
bool cfi_verify_call(u_int32_t target_address);
bool cfi_verify_return(u_int32_t return_address);
int cfi_check_control_flow(u_int32_t from, u_int32_t to);
bool cfi_is_enabled(void);

#endif

