#include "dep.h"
#include "../arch/memory.h"
#include "../kernel.h"

static bool dep_enabled = false;
static page_protection_t protected_pages[256];
static u_int32_t protected_page_count = 0;

int dep_init(void) {
    dep_enabled = DEP_ENABLED;
    protected_page_count = 0;
    kprintf("[DEP] Data Execution Prevention initialized\n");
    return 0;
}

int dep_set_page_protection(u_int32_t address, u_int32_t size, u_int8_t flags) {
    if (!dep_enabled) {
        return 0;
    }
    
    if (protected_page_count >= 256) {
        return -1;
    }
    
    protected_pages[protected_page_count].address = address;
    protected_pages[protected_page_count].size = size;
    protected_pages[protected_page_count].flags = flags;
    protected_page_count++;
    
    return 0;
}

bool dep_is_executable(u_int32_t address) {
    if (!dep_enabled) {
        return true;
    }
    
    for (u_int32_t i = 0; i < protected_page_count; i++) {
        if (address >= protected_pages[i].address && 
            address < protected_pages[i].address + protected_pages[i].size) {
            return (protected_pages[i].flags & PAGE_EXECUTE) != 0;
        }
    }
    
    return false;
}

int dep_mark_data_non_executable(u_int32_t address, u_int32_t size) {
    return dep_set_page_protection(address, size, PAGE_READ | PAGE_WRITE);
}

int dep_mark_code_executable(u_int32_t address, u_int32_t size) {
    return dep_set_page_protection(address, size, PAGE_EXECUTE_READ);
}

bool dep_is_enabled(void) {
    return dep_enabled;
}

