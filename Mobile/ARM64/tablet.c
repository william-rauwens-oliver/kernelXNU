// QEMU virtio-tablet-device, modern MMIO transport, split event queue.
// Coordinates are absolute (0...32767). Dispatch clicks at SYN_REPORT.
#include <stdint.h>
#include <stdbool.h>

#define N 32
#define REG(off) (*(volatile uint32_t *)(base + (off)))
static uintptr_t base;
static struct { uint64_t addr; uint32_t len; uint16_t flags, next; } desc[N]
    __attribute__((aligned(16)));
static volatile struct { uint16_t flags, index, slots[N], event; } avail;
static volatile struct {
    uint16_t flags, index;
    struct { uint32_t id, bytes; } slots[N];
    uint16_t event;
} used;
static volatile struct { uint16_t type, code; uint32_t value; } events[N];
static uint16_t last;
static void barrier(void) { __asm__ volatile("dmb sy" ::: "memory"); }
static void address(unsigned reg, uintptr_t addr) {
    REG(reg) = (uint32_t)addr;
    REG(reg + 4) = addr >> 32;
}

int32_t tablet_start(void) {
    for (base = 0x0a000000; base < 0x0a004000; base += 512) {
        if (REG(0) == 0x74726976 && REG(4) == 2 && REG(8) == 18) break;
    }
    if (base == 0x0a004000) goto fail;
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
    address(0x80, (uintptr_t)desc);
    address(0x90, (uintptr_t)&avail);
    address(0xa0, (uintptr_t)&used);
    for (unsigned i = 0; i < N; ++i) {
        desc[i].addr = (uintptr_t)&events[i];
        desc[i].len = sizeof(events[i]);
        desc[i].flags = 2; // device writes
        avail.slots[i] = i;
    }
    avail.flags = 1; // polled
    avail.index = N;
    barrier();
    REG(0x44) = 1;
    REG(0x70) = 15;
    REG(0x50) = 0;
    return 1;
fail:
    base = 0;
    return 0;
}

int32_t tablet_poll(void) {
    static uint32_t x, y;
    static bool press;
    if (!base) return -1;
    while (last != used.index) {
        barrier();
        unsigned i = last++ % N;
        uint32_t id = used.slots[i].id;
        if (id >= N || used.slots[i].bytes != sizeof(events[id])) {
            base = 0;
            return -1;
        }
        uint16_t type = events[id].type, code = events[id].code;
        uint32_t value = events[id].value;
        avail.slots[avail.index % N] = id;
        barrier();
        ++avail.index;
        barrier();
        REG(0x50) = 0;
        if (type == 3 && code == 0) x = value;
        if (type == 3 && code == 1) y = value;
        if (type == 1 && code == 0x110 && value == 1) press = true;
        if (type == 0 && code == 0 && press) {
            press = false;
            return (int32_t)((y * 874 / 32768) << 16 | (x * 402 / 32768));
        }
    }
    return -1;
}
