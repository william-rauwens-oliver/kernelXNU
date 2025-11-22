#include "memory.h"
#include "../kernel.h"

#define HEAP_START 0x200000
#define HEAP_SIZE  0x1000000
#define PAGE_FRAME_SIZE 4096

static char heap[HEAP_SIZE];
static u_int32_t heap_offset = 0;
static page_frame_t* free_frames = NULL;

void memory_init(void) {
    heap_offset = 0;
    free_frames = NULL;
    kprintf("[Memory] Gestionnaire de mémoire initialisé\n");
}

void* kmalloc(size_t size) {
    if (heap_offset + size > HEAP_SIZE) {
        kernel_panic("Mémoire insuffisante");
        return NULL;
    }
    
    void* ptr = (void*)(HEAP_START + heap_offset);
    heap_offset += ALIGN_UP(size, 8);
    return ptr;
}

void kfree(void* ptr) {
    (void)ptr;
}

page_frame_t* alloc_page_frame(void) {
    page_frame_t* frame = (page_frame_t*)kmalloc(sizeof(page_frame_t));
    if (!frame) {
        return NULL;
    }
    frame->address = 0;
    frame->allocated = true;
    frame->next = NULL;
    
    return frame;
}

void free_page_frame(page_frame_t* frame) {
    if (frame) {
        frame->allocated = false;
        frame->next = free_frames;
        free_frames = frame;
    }
}

