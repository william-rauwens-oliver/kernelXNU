ENTRY(_start)
MEMORY { RAM (rwx) : ORIGIN = 0x40080000, LENGTH = 127M }
SECTIONS {
  .text : { KEEP(*(.text.boot)) *(.text*) } > RAM
  .rodata : { *(.rodata*) *(.swift*) } > RAM
  .data : { *(.data*) *(.got*) } > RAM
  .bss (NOLOAD) : ALIGN(16) {
    __bss_start = .;
    *(.bss*) *(COMMON)
    . = ALIGN(16);
    __bss_end = .;
    . += 256K;
    __stack_top = .;
  } > RAM
}
