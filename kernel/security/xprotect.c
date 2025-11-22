#include "xprotect.h"
#include "../arch/interrupts.h"
#include "../kernel.h"

static yara_signature_t signatures[MAX_YARA_SIGNATURES];
static u_int32_t signature_count = 0;
static quarantine_entry_t quarantine[MAX_QUARANTINE_ENTRIES];
static u_int32_t quarantine_count = 0;
static bool xprotect_initialized = false;

int xprotect_init(void) {
    signature_count = 0;
    quarantine_count = 0;
    xprotect_initialized = true;
    
    xprotect_add_signature("Trojan.Generic", "\x4D\x5A");
    xprotect_add_signature("Malware.Shellcode", "\x90\x90\x90");
    
    kprintf("[XProtect] Initialized with %u signatures\n", signature_count);
    return 0;
}

int xprotect_add_signature(const char* name, const char* pattern) {
    if (!xprotect_initialized) {
        return -1;
    }
    
    if (signature_count >= MAX_YARA_SIGNATURES) {
        return -1;
    }
    
    strncpy(signatures[signature_count].name, name, 63);
    signatures[signature_count].name[63] = '\0';
    strncpy(signatures[signature_count].pattern, pattern, 255);
    signatures[signature_count].pattern[255] = '\0';
    signatures[signature_count].pattern_len = strlen(pattern);
    
    signature_count++;
    return 0;
}

bool xprotect_is_malware(const void* data, size_t size) {
    if (!xprotect_initialized || !data) {
        return false;
    }
    
    const u_int8_t* bytes = (const u_int8_t*)data;
    
    for (u_int32_t i = 0; i < signature_count; i++) {
        if (signatures[i].pattern_len > size) {
            continue;
        }
        
        for (size_t j = 0; j <= size - signatures[i].pattern_len; j++) {
            if (memcmp(bytes + j, signatures[i].pattern, signatures[i].pattern_len) == 0) {
                kprintf("[XProtect] Malware detected: %s\n", signatures[i].name);
                return true;
            }
        }
    }
    
    return false;
}

int xprotect_scan_file(const char* path, const void* data, size_t size) {
    if (xprotect_is_malware(data, size)) {
        quarantine_add(path);
        kprintf("[XProtect] File quarantined: %s\n", path);
        return -1;
    }
    
    return 0;
}

int quarantine_add(const char* path) {
    if (quarantine_count >= MAX_QUARANTINE_ENTRIES) {
        return -1;
    }
    
    strncpy(quarantine[quarantine_count].path, path, 255);
    quarantine[quarantine_count].path[255] = '\0';
    quarantine[quarantine_count].timestamp = timer_get_ticks();
    quarantine[quarantine_count].blocked = true;
    
    quarantine_count++;
    return 0;
}

int quarantine_remove(const char* path) {
    for (u_int32_t i = 0; i < quarantine_count; i++) {
        if (strncmp(quarantine[i].path, path, 255) == 0) {
            quarantine[i].blocked = false;
            return 0;
        }
    }
    return -1;
}

bool quarantine_is_quarantined(const char* path) {
    for (u_int32_t i = 0; i < quarantine_count; i++) {
        if (strncmp(quarantine[i].path, path, 255) == 0 && quarantine[i].blocked) {
            return true;
        }
    }
    return false;
}

