#include "heap_protection.h"
#include "../arch/memory.h"
#include "../kernel.h"

static bool heap_protection_enabled = false;

int heap_protection_init(void) {
    heap_protection_enabled = true;
    kprintf("[Heap Protection] Initialized\n");
    return 0;
}

void* heap_protected_alloc(size_t size) {
    if (!heap_protection_enabled) {
        return kmalloc(size);
    }
    
    size_t total_size = sizeof(heap_block_t) + size + HEAP_GUARD_SIZE * 2;
    heap_block_t* block = (heap_block_t*)kmalloc(total_size);
    
    if (!block) {
        return NULL;
    }
    
    block->canary_front = HEAP_CANARY_VALUE;
    block->size = size;
    block->canary_back = HEAP_CANARY_VALUE;
    block->allocated = true;
    
    u_int8_t* guard_front = (u_int8_t*)(block + 1);
    u_int8_t* guard_back = guard_front + size;
    
    memset(guard_front - HEAP_GUARD_SIZE, 0xAA, HEAP_GUARD_SIZE);
    memset(guard_back, 0xAA, HEAP_GUARD_SIZE);
    
    return guard_front;
}

void heap_protected_free(void* ptr) {
    if (!ptr || !heap_protection_enabled) {
        return;
    }
    
    heap_block_t* block = (heap_block_t*)((u_int8_t*)ptr - sizeof(heap_block_t));
    
    if (!heap_verify_block(ptr)) {
        kernel_panic("Heap: Buffer overflow detected");
        return;
    }
    
    block->allocated = false;
    kfree(block);
}

bool heap_verify_block(void* ptr) {
    if (!ptr || !heap_protection_enabled) {
        return true;
    }
    
    heap_block_t* block = (heap_block_t*)((u_int8_t*)ptr - sizeof(heap_block_t));
    
    if (block->canary_front != HEAP_CANARY_VALUE) {
        return false;
    }
    
    if (block->canary_back != HEAP_CANARY_VALUE) {
        return false;
    }
    
    u_int8_t* guard_front = (u_int8_t*)(block + 1) - HEAP_GUARD_SIZE;
    u_int8_t* guard_back = (u_int8_t*)(block + 1) + block->size;
    
    for (u_int32_t i = 0; i < HEAP_GUARD_SIZE; i++) {
        if (guard_front[i] != 0xAA || guard_back[i] != 0xAA) {
            return false;
        }
    }
    
    return true;
}

int heap_protection_enable(void) {
    heap_protection_enabled = true;
    return 0;
}

bool heap_protection_is_enabled(void) {
    return heap_protection_enabled;
}

