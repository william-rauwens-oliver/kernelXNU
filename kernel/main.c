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
#include "security/system_integrity.h"
#include "security/code_signing.h"
#include "security/sandbox.h"
#include "security/data_vault.h"
#include "security/xprotect.h"
#include "security/firewall.h"
#include "security/boot_chain.h"
#include "security/stack_canary.h"
#include "security/aslr.h"
#include "security/dep.h"
#include "security/cfi.h"
#include "security/pointer_auth.h"
#include "security/heap_protection.h"
#include "security/kaslr.h"
#include "security/rop_protection.h"

void kernel_init(void) {
    memory_init();
    arch_init();
    kprintf("=== Noyau XNU-like initialisé ===\n");
    kprintf("Version: 1.0.0\n");
    kprintf("Architecture: x86_32\n\n");
    
    kprintf("[Boot Chain] Initialisation de la chaîne de démarrage...\n");
    if (boot_chain_init() != 0) {
        kernel_panic("Boot Chain initialization failed");
    }
    
    kprintf("[Secure Boot] Initialisation du démarrage sécurisé...\n");
    if (secure_boot_init() != 0) {
        kernel_panic("Secure Boot failed");
    }
    
    kprintf("[System Integrity] Initialisation de la protection d'intégrité...\n");
    if (system_integrity_init() != 0) {
        kernel_panic("System Integrity Protection failed");
    }
    
    kprintf("[Code Signing] Initialisation de la signature de code...\n");
    if (code_signing_init() != 0) {
        kernel_panic("Code Signing initialization failed");
    }
    
    kprintf("[Sandbox] Initialisation du sandboxing...\n");
    if (sandbox_init() != 0) {
        kernel_panic("Sandbox initialization failed");
    }
    
    kprintf("[Data Vault] Initialisation du coffre-fort de données...\n");
    if (data_vault_init() != 0) {
        kernel_panic("Data Vault initialization failed");
    }
    
    kprintf("[XProtect] Initialisation de la protection anti-malware...\n");
    if (xprotect_init() != 0) {
        kernel_panic("XProtect initialization failed");
    }
    
    kprintf("[Firewall] Initialisation du pare-feu...\n");
    if (firewall_init() != 0) {
        kernel_panic("Firewall initialization failed");
    }
    
    kprintf("[Data Protection] Initialisation de la protection des données...\n");
    if (data_protection_init() != 0) {
        kernel_panic("Data Protection initialization failed");
    }
    
    kprintf("[Stack Canary] Initialisation de la protection stack...\n");
    stack_canary_init();
    
    kprintf("[ASLR] Initialisation de l'Address Space Layout Randomization...\n");
    aslr_init();
    
    kprintf("[DEP] Initialisation de Data Execution Prevention...\n");
    if (dep_init() != 0) {
        kernel_panic("DEP initialization failed");
    }
    
    kprintf("[CFI] Initialisation de Control Flow Integrity...\n");
    if (cfi_init() != 0) {
        kernel_panic("CFI initialization failed");
    }
    
    kprintf("[PAC] Initialisation de Pointer Authentication...\n");
    if (pac_init() != 0) {
        kernel_panic("PAC initialization failed");
    }
    
    kprintf("[Heap Protection] Initialisation de la protection heap...\n");
    if (heap_protection_init() != 0) {
        kernel_panic("Heap Protection initialization failed");
    }
    
    kprintf("[KASLR] Initialisation de Kernel ASLR...\n");
    kaslr_init();
    
    kprintf("[ROP Protection] Initialisation de la protection ROP...\n");
    if (rop_protection_init() != 0) {
        kernel_panic("ROP Protection initialization failed");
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

