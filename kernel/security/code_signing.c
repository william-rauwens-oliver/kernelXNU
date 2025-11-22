#include "code_signing.h"
#include "../kernel.h"

static bool code_signing_initialized = false;

int code_signing_init(void) {
    code_signing_initialized = true;
    kprintf("[Code Signing] Initialized\n");
    return 0;
}

signing_status_t code_signing_verify(const void* binary, size_t size, const code_signature_t* signature) {
    if (!code_signing_initialized) {
        return SIGNING_STATUS_UNSIGNED;
    }
    
    if (!signature || signature->magic != 0xFADE0C02) {
        return SIGNING_STATUS_UNSIGNED;
    }
    
    u_int32_t hash = 0;
    const u_int8_t* data = (const u_int8_t*)binary;
    for (size_t i = 0; i < size; i++) {
        hash += data[i];
        hash = (hash << 1) | (hash >> 31);
    }
    
    if (signature->certificate_chain_offset == APPLE_ROOT_CA) {
        if (code_signing_is_notarized(signature)) {
            return SIGNING_STATUS_NOTARIZED;
        }
        return SIGNING_STATUS_VALID;
    }
    
    return SIGNING_STATUS_INVALID;
}

int code_signing_sign(void* binary, size_t size, code_signature_t* signature) {
    if (!code_signing_initialized) {
        return -1;
    }
    
    signature->magic = 0xFADE0C02;
    signature->length = sizeof(code_signature_t);
    signature->certificate_chain_offset = APPLE_ROOT_CA;
    signature->signature_offset = 0;
    
    u_int32_t hash = 0;
    const u_int8_t* data = (const u_int8_t*)binary;
    for (size_t i = 0; i < size; i++) {
        hash += data[i];
        hash = (hash << 1) | (hash >> 31);
    }
    
    memcpy(signature->signature, &hash, sizeof(hash));
    memset(signature->signature + sizeof(hash), 0, CODE_SIGNATURE_SIZE - sizeof(hash));
    
    return 0;
}

bool code_signing_is_notarized(const code_signature_t* signature) {
    if (!signature) {
        return false;
    }
    
    return (signature->signature[0] & 0x80) != 0;
}

int gatekeeper_check(const char* path, const code_signature_t* signature) {
    if (!code_signing_initialized) {
        return -1;
    }
    
    signing_status_t status = code_signing_verify(NULL, 0, signature);
    
    if (status == SIGNING_STATUS_UNSIGNED) {
        kprintf("[Gatekeeper] Blocked unsigned binary: %s\n", path);
        return -1;
    }
    
    if (status == SIGNING_STATUS_INVALID) {
        kprintf("[Gatekeeper] Blocked invalid signature: %s\n", path);
        return -1;
    }
    
    kprintf("[Gatekeeper] Allowed: %s (status: %d)\n", path, status);
    return 0;
}

