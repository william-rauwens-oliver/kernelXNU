# Run from the repository root using make -f Mobile/Makefile.
TOOLS ?= $(if $(wildcard build/swift/bin/swiftc),build/swift/bin/,)
OUT := build/mobile
ARM := Mobile/ARM64
CORE := $(wildcard Mobile/Core/*.swift)
XNU := Vendor/xnu/pexpert
TARGET := aarch64-none-none-elf
QEMU := qemu-system-aarch64 -M virt,gic-version=2 -cpu cortex-a72 -m 128M -device ramfb -global virtio-mmio.force-legacy=false -device virtio-tablet-device -kernel $(OUT)/phone.elf
.PHONY: image run smoke test
image: $(OUT)/phone.elf

$(OUT):
	mkdir -p $@

$(OUT)/start.o: $(ARM)/start.S | $(OUT)
	$(TOOLS)clang --target=$(TARGET) -c $< -o $@

$(OUT)/virt.o: $(ARM)/virt.c $(ARM)/include/sys/cdefs.h $(XNU)/pexpert/arm64/boot.h | $(OUT)
	$(TOOLS)clang --target=$(TARGET) -ffreestanding -O2 -Wall -Werror -I$(ARM)/include -I$(XNU) -c $< -o $@

ASSETS := $(ARM)/assets.c Mobile/Font/Inter.atlas Mobile/Design/Wallpaper.rgb

$(OUT)/assets.o: $(ASSETS) | $(OUT)
	$(TOOLS)clang --target=$(TARGET) -ffreestanding -O2 -c $< -o $@

$(OUT)/host-assets.o: $(ASSETS) | $(OUT)
	clang -c $< -o $@

$(OUT)/%.o: $(ARM)/%.c | $(OUT)
	$(TOOLS)clang --target=$(TARGET) -ffreestanding -O2 -Wall -Werror -c $< -o $@

$(OUT)/swift.o: $(ARM)/Main.swift $(CORE) | $(OUT)
	$(TOOLS)swiftc -target $(TARGET) -D KERNEL_ARM64 -enable-experimental-feature Embedded -wmo -Osize -parse-as-library -Xfrontend -disable-stack-protector -Xfrontend -function-sections -c $^ -o $@

$(OUT)/phone.elf: $(OUT)/start.o $(OUT)/virt.o $(OUT)/tablet.o $(OUT)/storage.o $(OUT)/assets.o $(OUT)/swift.o $(ARM)/virt.ld
	$(TOOLS)ld.lld --gc-sections -T $(ARM)/virt.ld $(filter %.o,$^) -o $@

$(OUT)/preferences.img: | $(OUT)
	python3 -c 'open("$@", "xb").write(b"KXNUCFG1\x00\xff" + bytes(502))'

run: image $(OUT)/preferences.img
	$(QEMU) -serial stdio -drive if=none,id=prefs,format=raw,file=$(OUT)/preferences.img,cache=writethrough -device virtio-blk-device,drive=prefs

smoke: image
	python3 Mobile/Tests/boot.py $(QEMU)

test: $(OUT)/host-assets.o | $(OUT)
	swiftc $(CORE) Mobile/Tests/main.swift $(OUT)/host-assets.o -o $(OUT)/test
	$(OUT)/test
