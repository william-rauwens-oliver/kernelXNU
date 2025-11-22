#include "system_integrity.h"
#include "../kernel.h"

static bool sip_enabled = false;
static char protected_paths[SIP_PROTECTED_PATHS_MAX][256];
static sip_protection_t path_protections[SIP_PROTECTED_PATHS_MAX];
static u_int32_t protected_path_count = 0;

int system_integrity_init(void) {
    if (!SIP_ENABLED) {
        return 0;
    }
    
    sip_enabled = true;
    protected_path_count = 0;
    
    system_integrity_protect_path("/System", SIP_PROTECTION_FILESYSTEM);
    system_integrity_protect_path("/usr", SIP_PROTECTION_FILESYSTEM);
    system_integrity_protect_path("/bin", SIP_PROTECTION_FILESYSTEM);
    system_integrity_protect_path("/sbin", SIP_PROTECTION_FILESYSTEM);
    
    kprintf("[System Integrity] Protection enabled\n");
    return 0;
}

int system_integrity_protect_path(const char* path, sip_protection_t protection) {
    if (!sip_enabled) {
        return -1;
    }
    
    if (protected_path_count >= SIP_PROTECTED_PATHS_MAX) {
        return -1;
    }
    
    strncpy(protected_paths[protected_path_count], path, 255);
    protected_paths[protected_path_count][255] = '\0';
    path_protections[protected_path_count] = protection;
    protected_path_count++;
    
    return 0;
}

int system_integrity_check_path(const char* path) {
    if (!sip_enabled) {
        return 0;
    }
    
    for (u_int32_t i = 0; i < protected_path_count; i++) {
        size_t len = strlen(protected_paths[i]);
        if (strncmp(path, protected_paths[i], len) == 0) {
            return -1;
        }
    }
    
    return 0;
}

bool system_integrity_is_protected(const char* path) {
    return system_integrity_check_path(path) != 0;
}

int system_integrity_enforce_protection(void) {
    if (!sip_enabled) {
        return 0;
    }
    
    kprintf("[System Integrity] Protection enforced\n");
    return 0;
}

