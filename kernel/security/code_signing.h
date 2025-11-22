#ifndef CODE_SIGNING_H
#define CODE_SIGNING_H

#include "../kernel.h"

#define CODE_SIGNATURE_SIZE 256
#define APPLE_ROOT_CA 0x4150504C

typedef struct code_signature {
    u_int32_t magic;
    u_int32_t length;
    u_int32_t certificate_chain_offset;
    u_int32_t signature_offset;
    u_int8_t signature[CODE_SIGNATURE_SIZE];
} code_signature_t;

typedef enum {
    SIGNING_STATUS_UNSIGNED,
    SIGNING_STATUS_VALID,
    SIGNING_STATUS_INVALID,
    SIGNING_STATUS_NOTARIZED
} signing_status_t;

int code_signing_init(void);
signing_status_t code_signing_verify(const void* binary, size_t size, const code_signature_t* signature);
int code_signing_sign(void* binary, size_t size, code_signature_t* signature);
bool code_signing_is_notarized(const code_signature_t* signature);
int gatekeeper_check(const char* path, const code_signature_t* signature);

#endif

