#!/bin/bash
# Script de lancement rapide du noyau

echo "=== Lancement du noyau dans QEMU ==="
echo "Appuyez sur Ctrl+Alt+G pour libérer la souris"
echo "Appuyez sur Ctrl+Alt+Q pour quitter"
echo ""

# QEMU avec support Multiboot - format correct
qemu-system-x86_64 \
    -kernel kernel.bin \
    -m 128M \
    -no-reboot \
    -no-shutdown \
    -nographic \
    -monitor none \
    -serial stdio \
    -append "" \
    -machine type=pc

