#include "kernel.h"
#include "stdarg.h"

#define VGA_MEMORY 0xB8000
#define VGA_WIDTH 80
#define VGA_HEIGHT 25

static u_int16_t* vga_buffer = (u_int16_t*)VGA_MEMORY;
static u_int32_t cursor_x = 0;
static u_int32_t cursor_y = 0;
#define COLOR_BLACK   0
#define COLOR_BLUE    1
#define COLOR_GREEN   2
#define COLOR_CYAN    3
#define COLOR_RED     4
#define COLOR_MAGENTA 5
#define COLOR_BROWN   6
#define COLOR_GRAY    7
#define COLOR_DARK_GRAY    8
#define COLOR_LIGHT_BLUE   9
#define COLOR_LIGHT_GREEN  10
#define COLOR_LIGHT_CYAN   11
#define COLOR_LIGHT_RED    12
#define COLOR_LIGHT_MAGENTA 13
#define COLOR_YELLOW 14
#define COLOR_WHITE   15

#define MAKE_COLOR(fg, bg) ((bg << 4) | fg)
#define MAKE_ENTRY(c, color) ((u_int16_t)(c | (color << 8)))

static u_int8_t current_color = MAKE_COLOR(COLOR_WHITE, COLOR_BLACK);

static void move_cursor(void) {
    (void)cursor_x;
    (void)cursor_y;
}

static void scroll(void) {
    if (cursor_y >= VGA_HEIGHT) {
        for (u_int32_t i = 0; i < (VGA_HEIGHT - 1) * VGA_WIDTH; i++) {
            vga_buffer[i] = vga_buffer[i + VGA_WIDTH];
        }
        for (u_int32_t i = (VGA_HEIGHT - 1) * VGA_WIDTH; i < VGA_HEIGHT * VGA_WIDTH; i++) {
            vga_buffer[i] = MAKE_ENTRY(' ', current_color);
        }
        cursor_y = VGA_HEIGHT - 1;
    }
}
static void putchar(char c) {
    if (c == '\n') {
        cursor_x = 0;
        cursor_y++;
    } else if (c == '\r') {
        cursor_x = 0;
    } else if (c == '\t') {
        cursor_x = (cursor_x + 4) & ~3;
    } else {
        vga_buffer[cursor_y * VGA_WIDTH + cursor_x] = MAKE_ENTRY(c, current_color);
        cursor_x++;
    }
    
    if (cursor_x >= VGA_WIDTH) {
        cursor_x = 0;
        cursor_y++;
    }
    
    scroll();
    move_cursor();
}

void kputs(const char* str) {
    while (*str) {
        putchar(*str++);
    }
}
void kprintf(const char* format, ...) {
    va_list args;
    va_start(args, format);
    
    while (*format) {
        if (*format == '%') {
            format++;
            switch (*format) {
                case 'd':
                case 'i': {
                    int val = va_arg(args, int);
                    char buf[32];
                    int i = 0;
                    if (val < 0) {
                        putchar('-');
                        val = -val;
                    }
                    if (val == 0) {
                        putchar('0');
                    } else {
                        while (val > 0) {
                            buf[i++] = '0' + (val % 10);
                            val /= 10;
                        }
                        while (i > 0) {
                            putchar(buf[--i]);
                        }
                    }
                    break;
                }
                case 'u': {
                    u_int32_t val = va_arg(args, u_int32_t);
                    char buf[32];
                    int i = 0;
                    if (val == 0) {
                        putchar('0');
                    } else {
                        while (val > 0) {
                            buf[i++] = '0' + (val % 10);
                            val /= 10;
                        }
                        while (i > 0) {
                            putchar(buf[--i]);
                        }
                    }
                    break;
                }
                case 'x': {
                    u_int32_t val = va_arg(args, u_int32_t);
                    char hex[] = "0123456789abcdef";
                    kputs("0x");
                    if (val == 0) {
                        putchar('0');
                    } else {
                        char buf[32];
                        int i = 0;
                        while (val > 0) {
                            buf[i++] = hex[val % 16];
                            val /= 16;
                        }
                        while (i > 0) {
                            putchar(buf[--i]);
                        }
                    }
                    break;
                }
                case 's': {
                    const char* str = va_arg(args, const char*);
                    kputs(str);
                    break;
                }
                case 'c': {
                    char c = va_arg(args, int);
                    putchar(c);
                    break;
                }
                case '%':
                    putchar('%');
                    break;
                default:
                    putchar('%');
                    putchar(*format);
                    break;
            }
        } else {
            putchar(*format);
        }
        format++;
    }
    
    va_end(args);
}

