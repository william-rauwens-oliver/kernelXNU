#!/bin/bash

# Script de lancement du noyau avec QEMU

echo "=== Lancement du noyau XNU-like ==="
echo ""

# Vérifier si QEMU est installé
if ! command -v qemu-system-x86_64 &> /dev/null; then
    echo "Erreur: QEMU n'est pas installé."
    echo "Installez-le avec: brew install qemu"
    exit 1
fi

# Vérifier si le noyau existe
if [ ! -f "kernel.bin" ]; then
    echo "Erreur: kernel.bin n'existe pas."
    echo "Compilez d'abord avec: make"
    exit 1
fi

echo "Lancement de QEMU..."
echo "Appuyez sur Ctrl+Alt+G pour libérer la souris"
echo "Appuyez sur Ctrl+Alt+Q pour quitter"
echo ""

# Lancer QEMU avec le noyau
qemu-system-x86_64 \
    -kernel kernel.bin \
    -m 128M \
    -no-reboot \
    -no-shutdown \
    -display none \
    -nographic \
    -monitor none

