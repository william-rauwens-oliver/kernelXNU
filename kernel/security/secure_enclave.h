#ifndef SECURE_ENCLAVE_H
#define SECURE_ENCLAVE_H

#include "../kernel.h"

#define SECURE_ENCLAVE_MEMORY_SIZE 0x10000
#define MAX_KEYS 256

typedef struct secure_key {
    u_int32_t key_id;
    u_int8_t key_data[32];
    bool in_use;
} secure_key_t;

typedef struct secure_enclave {
    u_int8_t memory[SECURE_ENCLAVE_MEMORY_SIZE];
    secure_key_t keys[MAX_KEYS];
    u_int32_t key_count;
    bool initialized;
} secure_enclave_t;

int secure_enclave_init(void);
int secure_enclave_generate_key(u_int32_t key_id, u_int8_t* key_data, size_t key_size);
int secure_enclave_get_key(u_int32_t key_id, u_int8_t* key_data, size_t key_size);
int secure_enclave_delete_key(u_int32_t key_id);
int secure_enclave_encrypt_data(const u_int8_t* plaintext, size_t plaintext_size, u_int8_t* ciphertext, u_int32_t key_id);
int secure_enclave_decrypt_data(const u_int8_t* ciphertext, size_t ciphertext_size, u_int8_t* plaintext, u_int32_t key_id);
bool secure_enclave_is_initialized(void);

#endif

