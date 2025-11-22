#ifndef HEAP_PROTECTION_H
#define HEAP_PROTECTION_H

#include "../kernel.h"

#define HEAP_GUARD_SIZE 16
#define HEAP_CANARY_VALUE 0xCAFEBABE

typedef struct heap_block {
    u_int32_t canary_front;
    u_int32_t size;
    u_int32_t canary_back;
    bool allocated;
} heap_block_t;

int heap_protection_init(void);
void* heap_protected_alloc(size_t size);
void heap_protected_free(void* ptr);
bool heap_verify_block(void* ptr);
int heap_protection_enable(void);
bool heap_protection_is_enabled(void);

#endif

