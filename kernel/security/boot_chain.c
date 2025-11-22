#include "boot_chain.h"
#include "../kernel.h"

static boot_chain_entry_t chain[BOOT_CHAIN_STAGES];
static u_int32_t chain_count = 0;
static u_int32_t system_version = 0x01000000;
static bool boot_chain_initialized = false;

int boot_chain_init(void) {
    chain_count = 0;
    boot_chain_initialized = true;
    
    boot_chain_add_stage(BOOT_STAGE_ROM, 0x4150504C);
    boot_chain_add_stage(BOOT_STAGE_LLB, 0x4C4C4200);
    boot_chain_add_stage(BOOT_STAGE_IBOOT, 0x49424F54);
    boot_chain_add_stage(BOOT_STAGE_KERNEL, 0x4B45524E);
    
    kprintf("[Boot Chain] Initialized\n");
    return 0;
}

int boot_chain_add_stage(boot_stage_t stage, u_int32_t signature) {
    if (!boot_chain_initialized) {
        return -1;
    }
    
    if (chain_count >= BOOT_CHAIN_STAGES) {
        return -1;
    }
    
    chain[chain_count].stage = stage;
    chain[chain_count].signature = signature;
    chain[chain_count].verified = false;
    
    chain_count++;
    return 0;
}

int boot_chain_verify_stage(boot_stage_t stage) {
    if (!boot_chain_initialized) {
        return -1;
    }
    
    for (u_int32_t i = 0; i < chain_count; i++) {
        if (chain[i].stage == stage) {
            if (chain[i].signature == 0) {
                return -1;
            }
            
            if (i > 0 && !chain[i - 1].verified) {
                kernel_panic("Boot Chain: Previous stage not verified");
                return -1;
            }
            
            chain[i].verified = true;
            kprintf("[Boot Chain] Stage %d verified\n", stage);
            return 0;
        }
    }
    
    return -1;
}

bool boot_chain_is_verified(void) {
    if (!boot_chain_initialized) {
        return false;
    }
    
    for (u_int32_t i = 0; i < chain_count; i++) {
        if (!chain[i].verified) {
            return false;
        }
    }
    
    return true;
}

int boot_chain_prevent_downgrade(u_int32_t current_version, u_int32_t attempted_version) {
    if (attempted_version < current_version) {
        kprintf("[Boot Chain] Downgrade prevented: %x -> %x\n", current_version, attempted_version);
        return -1;
    }
    
    system_version = attempted_version;
    kprintf("[Boot Chain] Version updated: %x\n", attempted_version);
    return 0;
}

