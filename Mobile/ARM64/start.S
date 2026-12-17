.section .text.boot, "ax"
.global _start
_start:
    msr daifset, #0xf
    ldr x0, =__stack_top
    mov sp, x0
    // QEMU virt starts at EL1. Allow Swift to use SIMD registers.
    mov x0, #(3 << 20)
    msr cpacr_el1, x0
    isb
    ldr x0, =__bss_start
    ldr x1, =__bss_end
1:  cmp x0, x1
    b.hs 2f
    stp xzr, xzr, [x0], #16
    b 1b
2:  // Identity map with 1 GiB level-1 blocks. Device memory for MMIO,
    // normal non-cacheable RAM for Swift stacks, display and shared DMA.
    ldr x0, =l1_table
    ldr x1, =0x0060000000000401
    str x1, [x0]
    ldr x1, =0x40000705
    str x1, [x0, #8]
    dsb sy
    msr ttbr0_el1, x0
    mov x1, #0x4400
    msr mair_el1, x1
    ldr x1, =0x00800019
    msr tcr_el1, x1
    isb
    tlbi vmalle1
    dsb sy
    isb
    mrs x1, sctlr_el1
    orr x1, x1, #1
    msr sctlr_el1, x1
    isb
    bl swift_main
3:  wfe
    b 3b

.bss
.balign 4096
l1_table: .skip 4096
