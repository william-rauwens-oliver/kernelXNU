#ifndef IDT_H
#define IDT_H

#include "../kernel.h"

#define IDT_ENTRIES 256

void idt_init(void);
void idt_load(void);
void idt_set_gate(u_int8_t num, u_int32_t base, u_int16_t sel, u_int8_t flags);

#endif

