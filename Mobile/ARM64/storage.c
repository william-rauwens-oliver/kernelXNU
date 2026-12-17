// One dedicated VirtIO block sector. Never initialize or write an unknown disk.
#include <stdbool.h>
#include <stdint.h>

#define REG(off) (*(volatile uint32_t *)(base + (off)))
static uintptr_t base;
static volatile struct { uint64_t address; uint32_t size; uint16_t flags, next; }
    desc[8] __attribute__((aligned(16)));
static volatile struct { uint16_t flags, index, slots[8], event; } avail;
static volatile struct {
    uint16_t flags, index;
    struct { uint32_t id, bytes; } slots[8];
    uint16_t event;
} used;
static volatile struct { uint32_t type, reserved; uint64_t sector; } header;
static volatile uint8_t record[512], status;
static bool ready;
extern uint64_t millis(void);
static void fence(void) { __asm__ volatile("dmb sy" ::: "memory"); }
static void address(unsigned reg, uintptr_t addr) {
    REG(reg) = (uint32_t)addr;
    REG(reg + 4) = addr >> 32;
}

static bool transfer(bool write) {
    header.type = write ? 1 : 0;
    status = 0xff;
    desc[1].flags = write ? 1 : 3;
    uint16_t slot = avail.index;
    avail.slots[slot % 8] = 0;
    fence();
    avail.index = slot + 1;
    fence();
    REG(0x50) = 0;
    uint64_t start = millis();
    while (used.index == slot) {
        if (millis() - start > 1000) return false;
    }
    fence();
    return used.slots[slot % 8].id == 0 && status == 0;
}

int32_t load_preferences(void) {
    for (base = 0x0a000000; base < 0x0a004000; base += 512) {
        if (REG(0) == 0x74726976 && REG(4) == 2 && REG(8) == 2) break;
    }
    if (base == 0x0a004000) return -1;
    REG(0x70) = 0;
    REG(0x70) = 1;
    REG(0x70) = 3;
    REG(0x14) = 1;
    if (!(REG(0x10) & 1)) return -1;
    REG(0x24) = 1;
    REG(0x20) = 1;
    REG(0x24) = 0;
    REG(0x20) = 0;
    REG(0x70) = 11;
    if (!(REG(0x70) & 8) || REG(0x100) != 1 || REG(0x104) != 0) return -1;
    REG(0x30) = 0;
    if (REG(0x34) < 8) return -1;
    REG(0x38) = 8;
    address(0x80, (uintptr_t)desc);
    address(0x90, (uintptr_t)&avail);
    address(0xa0, (uintptr_t)&used);
    desc[0].address = (uintptr_t)&header;
    desc[0].size = sizeof(header);
    desc[0].flags = 1;
    desc[0].next = 1;
    desc[1].address = (uintptr_t)record;
    desc[1].size = sizeof(record);
    desc[1].next = 2;
    desc[2].address = (uintptr_t)&status;
    desc[2].size = 1;
    desc[2].flags = 2;
    avail.flags = 1;
    fence();
    REG(0x44) = 1;
    REG(0x70) = 15;
    if (!transfer(false)) return -1;
    for (unsigned i = 0; i < 8; ++i) {
        if (record[i] != "KXNUCFG1"[i]) return -1;
    }
    if (record[8] > 2 || (record[8] ^ record[9]) != 255) return -1;
    ready = true;
    return record[8];
}

uint8_t read_memo(uint32_t index) {
    if (!ready || index >= 96 || index >= record[10]) return 0;
    return record[11+index];
}
void stage_character(uint32_t index, uint8_t c) {
    if (ready && index < 96) record[11+index] = c;
}
int32_t save_preferences(uint8_t theme, uint8_t count) {
    if (count > 96) return -1;
    if (!ready || theme > 2) return -1;
    record[10] = count;
    for (unsigned i = count; i < 96; ++i) record[11+i] = 0;
    record[8] = theme;
    record[9] = ~theme;
    ready = transfer(true);
    return ready ? 0 : -1;
}

// Bytes 0...106 are the original theme and memo. The extension stays inside
// the same 512-byte private disk and is optional on existing installations.
uint8_t read_extension(uint32_t index) {
    if (!ready || index >= 405) return 0;
    return record[107 + index];
}
void stage_extension(uint32_t index, uint8_t value) {
    if (ready && index < 405) record[107 + index] = value;
}
