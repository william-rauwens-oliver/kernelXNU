#include "secure_enclave.h"
#include "aes.h"
#include "../arch/memory.h"

static secure_enclave_t enclave;

int secure_enclave_init(void) {
    memset(&enclave, 0, sizeof(secure_enclave_t));
    
    for (u_int32_t i = 0; i < MAX_KEYS; i++) {
        enclave.keys[i].in_use = false;
        enclave.keys[i].key_id = 0;
    }
    
    enclave.key_count = 0;
    enclave.initialized = true;
    
    kprintf("[Secure Enclave] Initialized\n");
    return 0;
}

int secure_enclave_generate_key(u_int32_t key_id, u_int8_t* key_data, size_t key_size) {
    if (!enclave.initialized) {
        return -1;
    }
    
    if (key_size > 32) {
        return -1;
    }
    
    for (u_int32_t i = 0; i < MAX_KEYS; i++) {
        if (enclave.keys[i].key_id == key_id && enclave.keys[i].in_use) {
            return -1;
        }
    }
    
    for (u_int32_t i = 0; i < MAX_KEYS; i++) {
        if (!enclave.keys[i].in_use) {
            enclave.keys[i].key_id = key_id;
            memcpy(enclave.keys[i].key_data, key_data, key_size);
            if (key_size < 32) {
                memset(enclave.keys[i].key_data + key_size, 0, 32 - key_size);
            }
            enclave.keys[i].in_use = true;
            enclave.key_count++;
            return 0;
        }
    }
    
    return -1;
}

int secure_enclave_get_key(u_int32_t key_id, u_int8_t* key_data, size_t key_size) {
    if (!enclave.initialized) {
        return -1;
    }
    
    for (u_int32_t i = 0; i < MAX_KEYS; i++) {
        if (enclave.keys[i].key_id == key_id && enclave.keys[i].in_use) {
            if (key_size < 32) {
                return -1;
            }
            memcpy(key_data, enclave.keys[i].key_data, 32);
            return 0;
        }
    }
    
    return -1;
}

int secure_enclave_delete_key(u_int32_t key_id) {
    if (!enclave.initialized) {
        return -1;
    }
    
    for (u_int32_t i = 0; i < MAX_KEYS; i++) {
        if (enclave.keys[i].key_id == key_id && enclave.keys[i].in_use) {
            memset(enclave.keys[i].key_data, 0, 32);
            enclave.keys[i].in_use = false;
            enclave.keys[i].key_id = 0;
            enclave.key_count--;
            return 0;
        }
    }
    
    return -1;
}

int secure_enclave_encrypt_data(const u_int8_t* plaintext, size_t plaintext_size, u_int8_t* ciphertext, u_int32_t key_id) {
    u_int8_t key[32];
    
    if (secure_enclave_get_key(key_id, key, 32) != 0) {
        return -1;
    }
    
    return aes_encrypt(plaintext, plaintext_size, ciphertext, key);
}

int secure_enclave_decrypt_data(const u_int8_t* ciphertext, size_t ciphertext_size, u_int8_t* plaintext, u_int32_t key_id) {
    u_int8_t key[32];
    
    if (secure_enclave_get_key(key_id, key, 32) != 0) {
        return -1;
    }
    
    return aes_decrypt(ciphertext, ciphertext_size, plaintext, key);
}

bool secure_enclave_is_initialized(void) {
    return enclave.initialized;
}

