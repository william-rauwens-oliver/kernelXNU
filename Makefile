CC = gcc
AS = nasm
LD = ld

CROSS_PREFIX := x86_64-elf-
ifneq ($(shell which $(CROSS_PREFIX)gcc 2>/dev/null),)
    CC = $(CROSS_PREFIX)gcc
    LD = $(CROSS_PREFIX)ld
    AS = $(CROSS_PREFIX)as
    HAS_CROSS = 1
else
    CC = gcc
    LD = ld
    AS = nasm
    HAS_CROSS = 0
endif

ifeq ($(HAS_CROSS),1)
    CFLAGS = -m32 -fno-stack-protector -fno-builtin -nostdlib -nostdinc \
             -fno-pic -fno-pie -Wall -Wextra -std=c11 -O2 -Wno-unused-parameter
    ASFLAGS = --32
    LDFLAGS = -m elf_i386 -T linker.ld
else
    CFLAGS = -fno-stack-protector -fno-builtin -nostdlib -nostdinc \
             -fno-pic -fno-pie -Wall -Wextra -std=c11 -O2 -Wno-unused-parameter
    ASFLAGS = -f elf
    LDFLAGS = -T linker.ld
endif

KERNEL_DIR = kernel
MACH_DIR = $(KERNEL_DIR)/mach
BSD_DIR = $(KERNEL_DIR)/bsd
IOKIT_DIR = $(KERNEL_DIR)/iokit
ARCH_DIR = $(KERNEL_DIR)/arch
SECURITY_DIR = $(KERNEL_DIR)/security

KERNEL_SRCS = $(wildcard $(KERNEL_DIR)/*.c)
MACH_SRCS = $(wildcard $(MACH_DIR)/*.c)
BSD_SRCS = $(wildcard $(BSD_DIR)/*.c)
IOKIT_SRCS = $(wildcard $(IOKIT_DIR)/*.c)
ARCH_SRCS = $(wildcard $(ARCH_DIR)/*.c)
SECURITY_SRCS = $(wildcard $(SECURITY_DIR)/*.c)
ASM_SRCS = $(wildcard $(KERNEL_DIR)/*.s) $(wildcard $(ARCH_DIR)/*.s) $(wildcard $(ARCH_DIR)/security_asm.s)

KERNEL_OBJS = $(KERNEL_SRCS:.c=.o)
MACH_OBJS = $(MACH_SRCS:.c=.o)
BSD_OBJS = $(BSD_SRCS:.c=.o)
IOKIT_OBJS = $(IOKIT_SRCS:.c=.o)
ARCH_OBJS = $(ARCH_SRCS:.c=.o)
SECURITY_OBJS = $(SECURITY_SRCS:.c=.o)
ASM_OBJS = $(ASM_SRCS:.s=.o)

BOOTLOADER_OBJ = bootloader.o
ALL_OBJS = $(BOOTLOADER_OBJ) $(KERNEL_OBJS) $(MACH_OBJS) $(BSD_OBJS) $(IOKIT_OBJS) $(ARCH_OBJS) $(SECURITY_OBJS) $(ASM_OBJS)

.PHONY: all clean run

all: kernel.bin

kernel.bin: $(ALL_OBJS) linker.ld
	@echo "Compilation réussie - $(words $(ALL_OBJS)) fichiers objets créés"
ifeq ($(HAS_CROSS),1)
	@if [ -f bootloader.o ] && [ -s bootloader.o ]; then \
		$(LD) $(LDFLAGS) -o $@ $(ALL_OBJS); \
	else \
		echo "Bootloader manquant - création d'un binaire sans Multiboot"; \
		$(LD) $(LDFLAGS) -o $@ $(filter-out bootloader.o,$(ALL_OBJS)); \
	fi
	@if [ -f $@ ] && [ -s $@ ]; then \
		echo "Binaire créé: $@"; \
		file $@; \
	else \
		echo "Binaire non créé"; \
	fi
else
	@echo "Cross-compilateur x86 non trouvé."
	@echo "Pour créer un vrai binaire exécutable, installez:"
	@echo "  brew install x86_64-elf-gcc x86_64-elf-binutils"
	@touch $@
endif

bootloader.o: bootloader.s
	@if command -v nasm >/dev/null 2>&1; then \
		nasm -f elf32 $< -o $@; \
	else \
		echo "NASM non installé - bootloader ignoré"; \
		touch $@; \
	fi

%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

%.o: %.s
	$(AS) $(ASFLAGS) $< -o $@

clean:
	rm -f $(ALL_OBJS) kernel.bin bootloader.o
	find $(KERNEL_DIR) -name "*.o" -delete

run: kernel.bin
	@bash scripts/run.sh

.PHONY: mobile mobile-run mobile-test mobile-smoke
mobile:
	$(MAKE) -f Mobile/Makefile image
mobile-run:
	$(MAKE) -f Mobile/Makefile run
mobile-test:
	$(MAKE) -f Mobile/Makefile test
mobile-smoke:
	$(MAKE) -f Mobile/Makefile smoke

.PHONY: mobile-bundle
mobile-bundle: mobile
	python3 Mobile/bundle.py
