#include "kernel.h"
#include "console.h"
#include "mach/mach.h"
#include "bsd/bsd.h"
#include "iokit/iokit.h"
#include "arch/interrupts.h"
#include "arch/memory.h"
#include "security/secure_boot.h"
#include "security/secure_enclave.h"
#include "security/data_protection.h"

void kernel_init(void) {
    memory_init();
    arch_init();
    kprintf("=== Noyau XNU-like initialisé ===\n");
    kprintf("Version: 1.0.0\n");
    kprintf("Architecture: x86_32\n\n");
    
    kprintf("[Secure Boot] Initialisation du démarrage sécurisé...\n");
    if (secure_boot_init() != 0) {
        kernel_panic("Secure Boot failed");
    }
    
    kprintf("[Data Protection] Initialisation de la protection des données...\n");
    if (data_protection_init() != 0) {
        kernel_panic("Data Protection initialization failed");
    }
    
    kprintf("[Mach] Initialisation du microkernel...\n");
    mach_init();
    kprintf("[BSD] Initialisation de la couche BSD...\n");
    bsd_init();
    kprintf("[IOKit] Initialisation du framework I/O...\n");
    iokit_init();
    enable_interrupts();
    kprintf("\n=== Noyau prêt ===\n");
    kprintf("Système opérationnel avec sécurité Apple-like.\n");
}

void kernel_main(void) __attribute__((section(".text")));
void kernel_main(void) {
    extern void* kernel_stack_top;
    (void)kernel_stack_top;
    kernel_init();
    while (1) {
    }
}

void kernel_panic(const char* message) {
    disable_interrupts();
    kprintf("\n*** KERNEL PANIC ***\n");
    kprintf("%s\n", message);
    kprintf("Système arrêté.\n");
    while (1) {
    }
}

