#!/bin/bash
# Test simple du noyau dans QEMU avec timeout

echo "=== Test du noyau (5 secondes) ==="
echo ""

timeout_cmd=""
if command -v gtimeout >/dev/null 2>&1; then
    timeout_cmd="gtimeout 5"
elif command -v timeout >/dev/null 2>&1; then
    timeout_cmd="timeout 5"
else
    timeout_cmd=""
fi

if [ -n "$timeout_cmd" ]; then
    $timeout_cmd qemu-system-x86_64 \
        -kernel kernel.bin \
        -m 128M \
        -nographic \
        -monitor none \
        -serial stdio \
        -no-reboot \
        -no-shutdown 2>&1 | head -30
else
    echo "Lancement de QEMU (appuyez sur Ctrl+C pour arrêter)..."
    qemu-system-x86_64 \
        -kernel kernel.bin \
        -m 128M \
        -nographic \
        -monitor none \
        -serial stdio \
        -no-reboot \
        -no-shutdown
fi

