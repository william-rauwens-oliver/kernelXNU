// QEMU VirtIO tablet and keyboard, modern MMIO transport, split event queue.
// Coordinates are absolute (0...32767). Dispatch clicks at SYN_REPORT.
#include <stdint.h>
#include <stdbool.h>

#define N 32
#define REG(off) (*(volatile uint32_t *)(base + (off)))
struct input_queue {
    uintptr_t base;
    struct { uint64_t addr; uint32_t len; uint16_t flags, next; } desc[N]
        __attribute__((aligned(16)));
    volatile struct { uint16_t flags, index, slots[N], event; } avail;
    volatile struct {
        uint16_t flags, index;
        struct { uint32_t id, bytes; } slots[N];
        uint16_t event;
    } used;
    volatile struct { uint16_t type, code; uint32_t value; } events[N];
    uint16_t last;
};
static struct input_queue keyboard, tablet;
static void barrier(void) { __asm__ volatile("dmb sy" ::: "memory"); }
static void address(uintptr_t base, unsigned reg, uintptr_t addr) {
    REG(reg) = (uint32_t)addr;
    REG(reg + 4) = addr >> 32;
}

static bool configure(uintptr_t base) {
    REG(0x70) = 0;
    REG(0x70) = 1;
    REG(0x70) = 3;
    REG(0x14) = 1;
    if (!(REG(0x10) & 1)) goto fail;
    REG(0x24) = 1;
    REG(0x20) = 1; // VIRTIO_F_VERSION_1
    REG(0x24) = 0;
    REG(0x20) = 0;
    REG(0x70) = 11;
    if (!(REG(0x70) & 8)) goto fail;
    REG(0x30) = 0;
    if (REG(0x34) < N) goto fail;
    REG(0x38) = N;
    // Ask for the EV_ABS capability bitmap. Only the tablet advertises axes.
    volatile uint8_t *config = (volatile uint8_t *)(base + 0x100);
    config[0] = 0x11;
    config[1] = 3;
    barrier();
    struct input_queue *q = config[2] ? &tablet : &keyboard;
    if (q->base) goto fail;
    q->base = base;
    address(base, 0x80, (uintptr_t)q->desc);
    address(base, 0x90, (uintptr_t)&q->avail);
    address(base, 0xa0, (uintptr_t)&q->used);
    for (unsigned i = 0; i < N; ++i) {
        q->desc[i].addr = (uintptr_t)&q->events[i];
        q->desc[i].len = sizeof(q->events[i]);
        q->desc[i].flags = 2; // device writes
        q->avail.slots[i] = i;
    }
    q->avail.flags = 1; // polled
    q->avail.index = N;
    barrier();
    REG(0x44) = 1;
    REG(0x70) = 15;
    REG(0x50) = 0;
    return 1;
fail:
    REG(0x70) = 0;
    return false;
}

int32_t tablet_start(void) {
    for (uintptr_t base = 0x0a000000; base < 0x0a004000; base += 512) {
        if (REG(0) == 0x74726976 && REG(4) == 2 && REG(8) == 18) configure(base);
    }
    return tablet.base != 0;
}

// Linux input key codes. Letters use the same AZERTY layout as the touch keys.
static int keycode(unsigned code) {
    if (code >= 2 && code <= 11) return "1234567890"[code-2];
    if (code >= 16 && code <= 25) return "azertyuiop"[code-16];
    if (code >= 30 && code <= 39) return "qsdfghjklm"[code-30];
    if (code >= 44 && code <= 49) return "wxcvbn"[code-44];
    switch (code) {
        case 1: case 102: return 27;
        case 14: return 8;
        case 28: return 13;
        case 57: return ' ';
        case 12: case 74: return '-';
        case 13: return '=';
        case 52: return '.';
        case 53: return '/';
        case 55: return '*';
        case 78: return '+';
        default: return -1;
    }
}

static int32_t poll_queue(struct input_queue *q) {
    uintptr_t base = q->base;
    static uint32_t x, y;
    static bool down, reported;
    if (!base) return -1;
    while (q->last != q->used.index) {
        barrier();
        unsigned i = q->last++ % N;
        uint32_t id = q->used.slots[i].id;
        if (id >= N || q->used.slots[i].bytes != sizeof(q->events[id])) {
            q->base = 0;
            return -1;
        }
        uint16_t type = q->events[id].type, code = q->events[id].code;
        uint32_t value = q->events[id].value;
        q->avail.slots[q->avail.index % N] = id;
        barrier();
        ++q->avail.index;
        barrier();
        REG(0x50) = 0;
        if (q == &keyboard) {
            if (type == 1 && value == 1) return keycode(code);
            continue;
        }
        if (type == 3 && code == 0) x = value;
        if (type == 3 && code == 1) y = value;
        if (type == 1 && code == 0x110) down = value != 0;
        if (type == 0 && code == 0 && (down || reported)) {
            // Pack press, movement and release with absolute guest coordinates.
            unsigned phase = down ? (reported ? 2 : 1) : 3;
            reported = down;
            if (x > 32767 || y > 32767) continue;
            return (int32_t)((phase << 28) | (y * 874 / 32768) << 16 | (x * 402 / 32768));
        }
    }
    return -1;
}

int32_t tablet_poll(void) { return poll_queue(&tablet); }
int32_t keyboard_poll(void) { return poll_queue(&keyboard); }
