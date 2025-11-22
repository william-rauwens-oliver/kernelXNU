#ifndef XPROTECT_H
#define XPROTECT_H

#include "../kernel.h"

#define MAX_YARA_SIGNATURES 128
#define MAX_QUARANTINE_ENTRIES 64

typedef struct yara_signature {
    char name[64];
    char pattern[256];
    u_int32_t pattern_len;
} yara_signature_t;

typedef struct quarantine_entry {
    char path[256];
    u_int64_t timestamp;
    bool blocked;
} quarantine_entry_t;

int xprotect_init(void);
int xprotect_add_signature(const char* name, const char* pattern);
int xprotect_scan_file(const char* path, const void* data, size_t size);
bool xprotect_is_malware(const void* data, size_t size);
int quarantine_add(const char* path);
int quarantine_remove(const char* path);
bool quarantine_is_quarantined(const char* path);

#endif

