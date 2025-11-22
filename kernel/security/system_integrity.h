#ifndef SYSTEM_INTEGRITY_H
#define SYSTEM_INTEGRITY_H

#include "../kernel.h"

#define SIP_ENABLED 1
#define SIP_PROTECTED_PATHS_MAX 256

typedef enum {
    SIP_PROTECTION_NONE,
    SIP_PROTECTION_FILESYSTEM,
    SIP_PROTECTION_KEXT,
    SIP_PROTECTION_DEBUG,
    SIP_PROTECTION_NVRAM
} sip_protection_t;

int system_integrity_init(void);
int system_integrity_check_path(const char* path);
int system_integrity_protect_path(const char* path, sip_protection_t protection);
bool system_integrity_is_protected(const char* path);
int system_integrity_enforce_protection(void);

#endif

