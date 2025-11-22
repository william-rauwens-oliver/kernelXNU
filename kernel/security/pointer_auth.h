#ifndef POINTER_AUTH_H
#define POINTER_AUTH_H

#include "../kernel.h"

#define PAC_ENABLED 1
#define PAC_KEY_A 0x12345678
#define PAC_KEY_B 0x87654321

typedef u_int64_t pac_ptr_t;

pac_ptr_t pac_sign_pointer(void* ptr, u_int32_t context);
void* pac_auth_pointer(pac_ptr_t signed_ptr, u_int32_t context);
bool pac_verify_pointer(pac_ptr_t signed_ptr, u_int32_t context);
int pac_init(void);
bool pac_is_enabled(void);

#endif

