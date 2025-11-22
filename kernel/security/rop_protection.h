#ifndef ROP_PROTECTION_H
#define ROP_PROTECTION_H

#include "../kernel.h"

#define ROP_PROTECTION_ENABLED 1
#define MAX_RETURN_ADDRESSES 256

typedef struct return_address {
    u_int32_t address;
    u_int32_t signature;
    bool valid;
} return_address_t;

int rop_protection_init(void);
int rop_register_return_address(u_int32_t address);
bool rop_verify_return_address(u_int32_t address);
int rop_check_gadget(u_int32_t address);
bool rop_is_enabled(void);

#endif

