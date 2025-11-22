#!/bin/bash

echo "=== Lancement du noyau XNU-like ==="
echo ""

if [ ! -f "kernel.bin" ]; then
    echo "Erreur: kernel.bin n'existe pas"
    echo "Compilez d'abord avec: make"
    exit 1
fi

echo "Lancement de QEMU..."
echo "Appuyez sur Ctrl+C pour arrêter"
echo ""

qemu-system-x86_64 \
    -kernel kernel.bin \
    -m 128M \
    -nographic \
    -no-reboot \
    -no-shutdown \
    -monitor none \
    -serial stdio \
    -machine type=pc

