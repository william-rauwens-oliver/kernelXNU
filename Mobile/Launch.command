#!/bin/sh
# Launch the prebuilt guest beside this script, or a local checkout.
set -eu
cd "$(dirname "$0")"
PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
export PATH
if ! command -v qemu-system-aarch64 >/dev/null 2>&1; then
    echo "Install QEMU first with brew install qemu."
    exit 1
fi
if [ ! -f phone.elf ]; then
    cd ..
    make mobile
    cd build/mobile
fi
if [ ! -e preferences.img ]; then
    # This disk belongs to this copy of the guest. Never truncate existing data.
    (set -C; { printf 'KXNUCFG1\000\377'; dd if=/dev/zero bs=502 count=1 2>/dev/null; } >preferences.img)
fi
if [ "$(wc -c <preferences.img)" -ne 512 ]; then
    echo "Unexpected disk size. Check preferences.img before launching."
    exit 1
fi
if [ "$(uname -s)" = Darwin ]; then
    set -- -display cocoa,show-cursor=on,zoom-to-fit=on
else
    set --
fi
exec qemu-system-aarch64 -name kernelXNU -M virt,gic-version=2 -cpu cortex-a72 -m 128M \
    -device ramfb -global virtio-mmio.force-legacy=false \
    -device virtio-tablet-device -device virtio-keyboard-device -kernel phone.elf \
    -drive if=none,id=prefs,format=raw,file=preferences.img,cache=writethrough \
    -device virtio-blk-device,drive=prefs -serial stdio "$@"
