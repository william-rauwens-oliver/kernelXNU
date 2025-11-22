#include "interrupts.h"
#include "gdt.h"
#include "idt.h"
#include "../kernel.h"

#define MAX_IRQ_HANDLERS 16
static irq_handler_t irq_handlers[MAX_IRQ_HANDLERS] = {NULL};
static u_int64_t timer_ticks = 0;

void arch_init(void) {
    gdt_init();
    idt_init();
    timer_init();
    kprintf("[Arch] Architecture initialisée\n");
}

void enable_interrupts(void) {
    __asm__ volatile("sti");
}

void disable_interrupts(void) {
    __asm__ volatile("cli");
}

void register_irq_handler(int irq, irq_handler_t handler) {
    if (irq >= 0 && irq < MAX_IRQ_HANDLERS) {
        irq_handlers[irq] = handler;
        kprintf("[Arch] Gestionnaire IRQ %d enregistré\n", irq);
    }
}

void unregister_irq_handler(int irq) {
    if (irq >= 0 && irq < MAX_IRQ_HANDLERS) {
        irq_handlers[irq] = NULL;
    }
}

void handle_irq(int irq) {
    if (irq >= 32 && irq < 48) {
        int irq_num = irq - 32;
        if (irq_num >= 0 && irq_num < MAX_IRQ_HANDLERS && irq_handlers[irq_num]) {
            irq_handlers[irq_num]();
        }
        if (irq >= 40) {
            __asm__ volatile("mov $0xA0, %al\n"
                           "outb %al, $0x20\n");
        }
        __asm__ volatile("mov $0x20, %al\n"
                       "outb %al, $0x20\n");
    }
}

static void timer_handler(void) {
    timer_ticks++;
}

void timer_init(void) {
    register_irq_handler(IRQ_TIMER, timer_handler);
    kprintf("[Arch] Timer initialisé\n");
}

u_int64_t timer_get_ticks(void) {
    return timer_ticks;
}

