#ifndef DATA_PROTECTION_H
#define DATA_PROTECTION_H

#include "../kernel.h"

#define FILEVAULT_KEY_ID 0x46494C45
#define DATAPROTECTION_KEY_ID 0x44415441

typedef enum {
    PROTECTION_CLASS_A,
    PROTECTION_CLASS_B,
    PROTECTION_CLASS_C,
    PROTECTION_CLASS_D
} protection_class_t;

int data_protection_init(void);
int data_protection_encrypt_file(const char* path, protection_class_t protection_class);
int data_protection_decrypt_file(const char* path, protection_class_t protection_class);
int filevault_encrypt_volume(const char* volume_path);
int filevault_decrypt_volume(const char* volume_path, const u_int8_t* password, size_t password_len);

#endif

