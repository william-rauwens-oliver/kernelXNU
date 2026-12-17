#include <stdint.h>
#include <stdbool.h>
#include <stddef.h>
typedef uintptr_t vm_offset_t;
typedef int boolean_t;
// Select XNU's public fixed-length command line variant, without iBoot headers.
#define TARGET_OS_SIMULATOR 1
#include <pexpert/arm64/boot.h>

#define MMIO32(a) (*(volatile uint32_t *)(uintptr_t)(a))
#define UART 0x09000000
#define FW 0x09020000
#define SW32 __builtin_bswap32
#define SW64 __builtin_bswap64

void put_byte(uint8_t c) {
    while (MMIO32(UART + 24) & 32) {}
    MMIO32(UART) = c;
}
int32_t get_byte(void) {
    return MMIO32(UART + 24) & 16 ? -1 : (int32_t)(MMIO32(UART) & 255);
}
uint64_t millis(void) {
    uint64_t ticks, freq;
    __asm__ volatile("mrs %0, cntpct_el0" : "=r"(ticks));
    __asm__ volatile("mrs %0, cntfrq_el0" : "=r"(freq));
    return ticks * 1000 / freq;
}
uint32_t seconds_utc(void) { return MMIO32(0x09010000); }

static uint8_t read8(void) { return *(volatile uint8_t *)FW; }
static uint32_t read_be(int n) {
    uint32_t result = 0;
    while (n--) result = result << 8 | read8();
    return result;
}
// fw_cfg file directory and DMA transport, both big-endian.
static uint32_t ramfb_key(void) {
    *(volatile uint16_t *)(FW + 8) = __builtin_bswap16(0x19);
    uint32_t count = read_be(4);
    for (uint32_t i = 0; i < count && i < 4096; ++i) {
        read_be(4);
        uint32_t key = read_be(2);
        read_be(2);
        bool match = true;
        for (unsigned j = 0; j < 56; ++j) {
            uint8_t c = read8();
            if (j < sizeof("etc/ramfb") && c != "etc/ramfb"[j]) match = false;
        }
        if (match) return key;
    }
    return 0;
}

static uint32_t pixels[402 * 874] __attribute__((aligned(4096)));
static uint32_t back[402 * 874];
void present_frame(void) {
    for (unsigned i = 0; i < 402 * 874; ++i) pixels[i] = back[i];
    __asm__ volatile("dsb sy" ::: "memory");
}
static boot_args args;
uint32_t *display_start(uint32_t w, uint32_t h) {
    if (w != 402 || h != 874) return NULL;
    args.Revision = kBootArgsRevision2;
    args.Version = kBootArgsVersion2;
    args.physBase = 0x40000000;
    args.memSize = 128UL << 20;
    args.Video = (Boot_Video){(uintptr_t)pixels, 1, w * 4, w, h, 32};
    const Boot_Video *v = &args.Video;
    uint32_t key = ramfb_key();
    if (!key || (v->v_depth & kBootVideoDepthMask) != 32) return NULL;
    volatile struct __attribute__((packed, aligned(4))) {
        uint64_t address;
        uint32_t fourcc, flags, width, height, stride;
    } cfg = {SW64(v->v_baseAddr), SW32(0x34325258), 0,
             SW32(v->v_width), SW32(v->v_height), SW32(v->v_rowBytes)};
    volatile struct { uint32_t control, size; uint64_t address; } dma = {
        SW32((key << 16) | 8 | 16), SW32(sizeof(cfg)), SW64((uintptr_t)&cfg)
    };
    __asm__ volatile("dsb sy" ::: "memory");
    *(volatile uint64_t *)(FW + 16) = SW64((uintptr_t)&dma);
    while (SW32(dma.control) & ~1u) {}
    __asm__ volatile("dsb sy" ::: "memory");
    return dma.control ? NULL : back;
}
void *memset(void *dst, int c, size_t n) {
    for (size_t i = 0; i < n; ++i) ((uint8_t *)dst)[i] = c;
    return dst;
}
void *memcpy(void *dst, const void *src, size_t n) {
    for (size_t i = 0; i < n; ++i) ((uint8_t *)dst)[i] = ((const uint8_t *)src)[i];
    return dst;
}

// GICv2 and the physical EL1 timer on QEMU virt. Keep exceptions masked.
// A pending PPI wakes WFI. Acknowledge it synchronously in the event loop.
#define GICD 0x08000000
#define GICC 0x08010000
void idle_start(void) {
    MMIO32(GICD + 0x100) = 1u << 30;
    MMIO32(GICD) = 1;
    MMIO32(GICC + 4) = 0xff;
    MMIO32(GICC) = 1;
}

void idle_until_tick(void) {
    uint64_t freq;
    __asm__ volatile("mrs %0, cntfrq_el0" : "=r"(freq));
    __asm__ volatile("msr cntp_tval_el0, %0\n"
                     "msr cntp_ctl_el0, %1\n"
                     "isb\n"
                     "wfi" :: "r"(freq / 100), "r"(1ul) : "memory");
    uint32_t irq = MMIO32(GICC + 12);
    __asm__ volatile("msr cntp_ctl_el0, xzr\nisb" ::: "memory");
    if ((irq & 1023) < 1020) MMIO32(GICC + 16) = irq;
}

// Swift may move overlapping fixed-capacity records within the launcher state.
void *memmove(void *dst, const void *src, size_t n) {
    uint8_t *d = dst;
    const uint8_t *s = src;
    if ((uintptr_t)d < (uintptr_t)s) {
        for (size_t i = 0; i < n; ++i) d[i] = s[i];
    } else {
        while (n > 0) { --n; d[n] = s[n]; }
    }
    return dst;
}
