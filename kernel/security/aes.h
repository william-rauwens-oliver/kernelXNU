#ifndef AES_H
#define AES_H

#include "../kernel.h"

#define AES_BLOCK_SIZE 16
#define AES_KEY_SIZE_128 16
#define AES_KEY_SIZE_256 32

int aes_encrypt(const u_int8_t* plaintext, size_t plaintext_size, u_int8_t* ciphertext, const u_int8_t* key);
int aes_decrypt(const u_int8_t* ciphertext, size_t ciphertext_size, u_int8_t* plaintext, const u_int8_t* key);
void aes_init(void);

#endif

