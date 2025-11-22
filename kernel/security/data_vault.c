#include "data_vault.h"
#include "secure_enclave.h"
#include "../arch/memory.h"
#include "../kernel.h"

static data_vault_t vaults[MAX_DATA_VAULTS];
static u_int32_t vault_count = 0;
static bool data_vault_initialized = false;

int data_vault_init(void) {
    memset(vaults, 0, sizeof(vaults));
    vault_count = 0;
    data_vault_initialized = true;
    kprintf("[Data Vault] Initialized\n");
    return 0;
}

int data_vault_create(const char* app_id, u_int32_t key_id) {
    if (!data_vault_initialized) {
        return -1;
    }
    
    if (vault_count >= MAX_DATA_VAULTS) {
        return -1;
    }
    
    for (u_int32_t i = 0; i < vault_count; i++) {
        if (strncmp(vaults[i].app_id, app_id, 63) == 0) {
            return -1;
        }
    }
    
    strncpy(vaults[vault_count].app_id, app_id, 63);
    vaults[vault_count].app_id[63] = '\0';
    vaults[vault_count].key_id = key_id;
    vaults[vault_count].active = true;
    vaults[vault_count].encrypted_data = NULL;
    vaults[vault_count].data_size = 0;
    
    vault_count++;
    kprintf("[Data Vault] Created vault for app: %s\n", app_id);
    return 0;
}

int data_vault_store(const char* app_id, const void* data, size_t size) {
    if (!data_vault_initialized) {
        return -1;
    }
    
    for (u_int32_t i = 0; i < vault_count; i++) {
        if (strncmp(vaults[i].app_id, app_id, 63) == 0 && vaults[i].active) {
            if (vaults[i].encrypted_data) {
                kfree(vaults[i].encrypted_data);
            }
            
            vaults[i].encrypted_data = (u_int8_t*)kmalloc(size);
            if (!vaults[i].encrypted_data) {
                return -1;
            }
            
            if (secure_enclave_encrypt_data((const u_int8_t*)data, size, 
                                            vaults[i].encrypted_data, 
                                            vaults[i].key_id) != 0) {
                kfree(vaults[i].encrypted_data);
                vaults[i].encrypted_data = NULL;
                return -1;
            }
            
            vaults[i].data_size = size;
            kprintf("[Data Vault] Stored data for app: %s (%zu bytes)\n", app_id, size);
            return 0;
        }
    }
    
    return -1;
}

int data_vault_retrieve(const char* app_id, void* data, size_t size) {
    if (!data_vault_initialized) {
        return -1;
    }
    
    for (u_int32_t i = 0; i < vault_count; i++) {
        if (strncmp(vaults[i].app_id, app_id, 63) == 0 && vaults[i].active) {
            if (!vaults[i].encrypted_data || vaults[i].data_size != size) {
                return -1;
            }
            
            if (secure_enclave_decrypt_data(vaults[i].encrypted_data, 
                                            vaults[i].data_size, 
                                            (u_int8_t*)data, 
                                            vaults[i].key_id) != 0) {
                return -1;
            }
            
            kprintf("[Data Vault] Retrieved data for app: %s\n", app_id);
            return 0;
        }
    }
    
    return -1;
}

int data_vault_delete(const char* app_id) {
    if (!data_vault_initialized) {
        return -1;
    }
    
    for (u_int32_t i = 0; i < vault_count; i++) {
        if (strncmp(vaults[i].app_id, app_id, 63) == 0 && vaults[i].active) {
            if (vaults[i].encrypted_data) {
                kfree(vaults[i].encrypted_data);
            }
            vaults[i].active = false;
            vaults[i].data_size = 0;
            kprintf("[Data Vault] Deleted vault for app: %s\n", app_id);
            return 0;
        }
    }
    
    return -1;
}

bool data_vault_exists(const char* app_id) {
    for (u_int32_t i = 0; i < vault_count; i++) {
        if (strncmp(vaults[i].app_id, app_id, 63) == 0 && vaults[i].active) {
            return true;
        }
    }
    return false;
}

