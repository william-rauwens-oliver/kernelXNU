#ifndef STACK_CANARY_H
#define STACK_CANARY_H

#include "../kernel.h"

#define CANARY_VALUE 0xDEADBEEF

void stack_canary_init(void);
u_int32_t stack_canary_generate(void);
bool stack_canary_check(u_int32_t canary);
void stack_canary_set(u_int32_t* canary_ptr);
bool stack_canary_verify(u_int32_t* canary_ptr);

#endif

