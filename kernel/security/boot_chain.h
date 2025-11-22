#ifndef BOOT_CHAIN_H
#define BOOT_CHAIN_H

#include "../kernel.h"

#define BOOT_CHAIN_STAGES 5

typedef enum {
    BOOT_STAGE_ROM,
    BOOT_STAGE_LLB,
    BOOT_STAGE_IBOOT,
    BOOT_STAGE_KERNEL,
    BOOT_STAGE_COMPLETE
} boot_stage_t;

typedef struct boot_chain_entry {
    boot_stage_t stage;
    u_int32_t signature;
    bool verified;
} boot_chain_entry_t;

int boot_chain_init(void);
int boot_chain_verify_stage(boot_stage_t stage);
int boot_chain_add_stage(boot_stage_t stage, u_int32_t signature);
bool boot_chain_is_verified(void);
int boot_chain_prevent_downgrade(u_int32_t current_version, u_int32_t attempted_version);

#endif

