#ifndef KASLR_H
#define KASLR_H

#include "../kernel.h"

#define KASLR_ENABLED 1
#define KASLR_OFFSET_MIN 0x1000000
#define KASLR_OFFSET_MAX 0x10000000

u_int32_t kaslr_get_offset(void);
void kaslr_init(void);
u_int32_t kaslr_randomize_kernel_base(u_int32_t base);
bool kaslr_is_enabled(void);

#endif
