#ifndef DATA_VAULT_H
#define DATA_VAULT_H

#include "../kernel.h"

#define MAX_DATA_VAULTS 32

typedef struct data_vault {
    char app_id[64];
    u_int8_t* encrypted_data;
    size_t data_size;
    u_int32_t key_id;
    bool active;
} data_vault_t;

int data_vault_init(void);
int data_vault_create(const char* app_id, u_int32_t key_id);
int data_vault_store(const char* app_id, const void* data, size_t size);
int data_vault_retrieve(const char* app_id, void* data, size_t size);
int data_vault_delete(const char* app_id);
bool data_vault_exists(const char* app_id);

#endif

