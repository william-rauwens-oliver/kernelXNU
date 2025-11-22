#ifndef ASLR_H
#define ASLR_H

#include "../kernel.h"

#define ASLR_ENABLED 1
#define ASLR_BASE_MIN 0x10000000
#define ASLR_BASE_MAX 0x7FFFFFFF
#define ASLR_ALIGNMENT 0x1000

u_int32_t aslr_randomize_base(void);
u_int32_t aslr_get_random_offset(void);
void aslr_init(void);
u_int32_t aslr_apply(u_int32_t base_address);
bool aslr_is_enabled(void);

#endif

