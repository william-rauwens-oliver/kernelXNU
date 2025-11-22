#ifndef KERNEL_H
#define KERNEL_H

typedef unsigned char      u_int8_t;
typedef unsigned short     u_int16_t;
typedef unsigned int       u_int32_t;
typedef unsigned long long u_int64_t;

typedef signed char        int8_t;
typedef signed short       int16_t;
typedef signed int         int32_t;
typedef signed long long   int64_t;

typedef u_int8_t           uint8_t;
typedef u_int16_t          uint16_t;
typedef u_int32_t          uint32_t;
typedef u_int64_t          uint64_t;

typedef unsigned int       size_t;
typedef signed int         ssize_t;
typedef int                bool;

#define true  1
#define false 0

#define NULL ((void*)0)
#define PAGE_SIZE 4096
#define KERNEL_STACK_SIZE 8192

#define ALIGN_UP(addr, align) (((addr) + (align) - 1) & ~((align) - 1))
#define ALIGN_DOWN(addr, align) ((addr) & ~((align) - 1))

void kernel_init(void);
void kernel_panic(const char* message);

void* kmalloc(size_t size);
void kfree(void* ptr);

void enable_interrupts(void);
void disable_interrupts(void);

void kprintf(const char* format, ...);
void kputs(const char* str);

void* memset(void* s, int c, size_t n);
void* memcpy(void* dest, const void* src, size_t n);
int memcmp(const void* s1, const void* s2, size_t n);
size_t strlen(const char* s);
char* strncpy(char* dest, const char* src, size_t n);
int strncmp(const char* s1, const char* s2, size_t n);
int snprintf(char* str, size_t size, const char* format, ...);

#endif

