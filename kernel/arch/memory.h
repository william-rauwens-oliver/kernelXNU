#ifndef MEMORY_H
#define MEMORY_H

#include "../kernel.h"

typedef struct page_frame {
    u_int32_t address;
    bool allocated;
    struct page_frame* next;
} page_frame_t;

typedef struct page_table_entry {
    u_int32_t present : 1;
    u_int32_t writable : 1;
    u_int32_t user : 1;
    u_int32_t pwt : 1;
    u_int32_t pcd : 1;
    u_int32_t accessed : 1;
    u_int32_t dirty : 1;
    u_int32_t page_size : 1;
    u_int32_t global : 1;
    u_int32_t available : 3;
    u_int32_t frame : 20;
} __attribute__((packed)) page_table_entry_t;

void memory_init(void);
void* kmalloc(size_t size);
void kfree(void* ptr);
page_frame_t* alloc_page_frame(void);
void free_page_frame(page_frame_t* frame);

#endif

