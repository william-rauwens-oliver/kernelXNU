#include "idt.h"
#include "interrupts.h"

struct idt_entry {
    u_int16_t base_lo;
    u_int16_t sel;
    u_int8_t always0;
    u_int8_t flags;
    u_int16_t base_hi;
} __attribute__((packed));

struct idt_ptr {
    u_int16_t limit;
    u_int32_t base;
} __attribute__((packed));

struct idt_entry idt[IDT_ENTRIES];
struct idt_ptr idtp;

extern void isr0();
extern void isr1();
extern void isr2();
extern void isr3();
extern void isr4();
extern void isr5();
extern void isr6();
extern void isr7();
extern void isr8();
extern void isr9();
extern void isr10();
extern void isr11();
extern void isr12();
extern void isr13();
extern void isr14();
extern void isr15();
extern void isr16();
extern void isr17();
extern void isr18();
extern void isr19();
extern void isr20();
extern void isr21();
extern void isr22();
extern void isr23();
extern void isr24();
extern void isr25();
extern void isr26();
extern void isr27();
extern void isr28();
extern void isr29();
extern void isr30();
extern void isr31();
extern void irq0();
extern void irq1();
extern void irq2();
extern void irq3();
extern void irq4();
extern void irq5();
extern void irq6();
extern void irq7();
extern void irq8();
extern void irq9();
extern void irq10();
extern void irq11();
extern void irq12();
extern void irq13();
extern void irq14();
extern void irq15();

void idt_set_gate(u_int8_t num, u_int32_t base, u_int16_t sel, u_int8_t flags) {
    idt[num].base_lo = (base & 0xFFFF);
    idt[num].base_hi = (base >> 16) & 0xFFFF;
    idt[num].sel = sel;
    idt[num].always0 = 0;
    idt[num].flags = flags;
}

void idt_init(void) {
    idtp.limit = (sizeof(struct idt_entry) * IDT_ENTRIES) - 1;
    idtp.base = (u_int32_t)&idt;
    
    memset(&idt, 0, sizeof(struct idt_entry) * IDT_ENTRIES);
    
    idt_set_gate(0, (u_int32_t)isr0, 0x08, 0x8E);
    idt_set_gate(1, (u_int32_t)isr1, 0x08, 0x8E);
    idt_set_gate(2, (u_int32_t)isr2, 0x08, 0x8E);
    idt_set_gate(3, (u_int32_t)isr3, 0x08, 0x8E);
    idt_set_gate(4, (u_int32_t)isr4, 0x08, 0x8E);
    idt_set_gate(5, (u_int32_t)isr5, 0x08, 0x8E);
    idt_set_gate(6, (u_int32_t)isr6, 0x08, 0x8E);
    idt_set_gate(7, (u_int32_t)isr7, 0x08, 0x8E);
    idt_set_gate(8, (u_int32_t)isr8, 0x08, 0x8E);
    idt_set_gate(9, (u_int32_t)isr9, 0x08, 0x8E);
    idt_set_gate(10, (u_int32_t)isr10, 0x08, 0x8E);
    idt_set_gate(11, (u_int32_t)isr11, 0x08, 0x8E);
    idt_set_gate(12, (u_int32_t)isr12, 0x08, 0x8E);
    idt_set_gate(13, (u_int32_t)isr13, 0x08, 0x8E);
    idt_set_gate(14, (u_int32_t)isr14, 0x08, 0x8E);
    idt_set_gate(15, (u_int32_t)isr15, 0x08, 0x8E);
    idt_set_gate(16, (u_int32_t)isr16, 0x08, 0x8E);
    idt_set_gate(17, (u_int32_t)isr17, 0x08, 0x8E);
    idt_set_gate(18, (u_int32_t)isr18, 0x08, 0x8E);
    idt_set_gate(19, (u_int32_t)isr19, 0x08, 0x8E);
    idt_set_gate(20, (u_int32_t)isr20, 0x08, 0x8E);
    idt_set_gate(21, (u_int32_t)isr21, 0x08, 0x8E);
    idt_set_gate(22, (u_int32_t)isr22, 0x08, 0x8E);
    idt_set_gate(23, (u_int32_t)isr23, 0x08, 0x8E);
    idt_set_gate(24, (u_int32_t)isr24, 0x08, 0x8E);
    idt_set_gate(25, (u_int32_t)isr25, 0x08, 0x8E);
    idt_set_gate(26, (u_int32_t)isr26, 0x08, 0x8E);
    idt_set_gate(27, (u_int32_t)isr27, 0x08, 0x8E);
    idt_set_gate(28, (u_int32_t)isr28, 0x08, 0x8E);
    idt_set_gate(29, (u_int32_t)isr29, 0x08, 0x8E);
    idt_set_gate(30, (u_int32_t)isr30, 0x08, 0x8E);
    idt_set_gate(31, (u_int32_t)isr31, 0x08, 0x8E);
    
    idt_set_gate(32, (u_int32_t)irq0, 0x08, 0x8E);
    idt_set_gate(33, (u_int32_t)irq1, 0x08, 0x8E);
    idt_set_gate(34, (u_int32_t)irq2, 0x08, 0x8E);
    idt_set_gate(35, (u_int32_t)irq3, 0x08, 0x8E);
    idt_set_gate(36, (u_int32_t)irq4, 0x08, 0x8E);
    idt_set_gate(37, (u_int32_t)irq5, 0x08, 0x8E);
    idt_set_gate(38, (u_int32_t)irq6, 0x08, 0x8E);
    idt_set_gate(39, (u_int32_t)irq7, 0x08, 0x8E);
    idt_set_gate(40, (u_int32_t)irq8, 0x08, 0x8E);
    idt_set_gate(41, (u_int32_t)irq9, 0x08, 0x8E);
    idt_set_gate(42, (u_int32_t)irq10, 0x08, 0x8E);
    idt_set_gate(43, (u_int32_t)irq11, 0x08, 0x8E);
    idt_set_gate(44, (u_int32_t)irq12, 0x08, 0x8E);
    idt_set_gate(45, (u_int32_t)irq13, 0x08, 0x8E);
    idt_set_gate(46, (u_int32_t)irq14, 0x08, 0x8E);
    idt_set_gate(47, (u_int32_t)irq15, 0x08, 0x8E);
    
    idt_load();
}

void idt_load(void) {
    __asm__ volatile("lidt (%0)" : : "r"(&idtp));
}

