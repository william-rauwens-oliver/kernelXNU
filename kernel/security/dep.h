#ifndef DEP_H
#define DEP_H

#include "../kernel.h"

#define DEP_ENABLED 1
#define PAGE_EXECUTE 0x01
#define PAGE_READ 0x02
#define PAGE_WRITE 0x04
#define PAGE_EXECUTE_READ 0x03
#define PAGE_EXECUTE_READ_WRITE 0x07

typedef struct page_protection {
    u_int32_t address;
    u_int32_t size;
    u_int8_t flags;
} page_protection_t;

int dep_init(void);
int dep_set_page_protection(u_int32_t address, u_int32_t size, u_int8_t flags);
bool dep_is_executable(u_int32_t address);
int dep_mark_data_non_executable(u_int32_t address, u_int32_t size);
int dep_mark_code_executable(u_int32_t address, u_int32_t size);
bool dep_is_enabled(void);

#endif

