#!/bin/bash
# Script de test QEMU avec différentes options

echo "=== Test du noyau dans QEMU ==="
echo ""

# Test 1: Format Multiboot standard
echo "Test 1: Format Multiboot standard"
qemu-system-x86_64 \
    -kernel kernel.bin \
    -m 128M \
    -nographic \
    -no-reboot \
    -no-shutdown \
    -monitor none \
    -serial stdio 2>&1 | head -50 &
QEMU_PID=$!
sleep 3
kill $QEMU_PID 2>/dev/null
wait $QEMU_PID 2>/dev/null

echo ""
echo "=== Test terminé ==="

