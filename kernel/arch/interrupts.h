#ifndef INTERRUPTS_H
#define INTERRUPTS_H

#include "../kernel.h"

#define IRQ_TIMER     0
#define IRQ_KEYBOARD  1
#define IRQ_SERIAL    4
#define IRQ_MOUSE     12

typedef void (*irq_handler_t)(void);

void handle_irq(int irq);

void arch_init(void);
void enable_interrupts(void);
void disable_interrupts(void);
void register_irq_handler(int irq, irq_handler_t handler);
void unregister_irq_handler(int irq);

void timer_init(void);
u_int64_t timer_get_ticks(void);

#endif

