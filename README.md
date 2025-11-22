# Noyau XNU-like

Implémentation éducative d'un noyau de type XNU (X is Not Unix), inspiré de l'architecture des systèmes d'exploitation Apple (iOS, iPadOS, macOS).

## Architecture

Le noyau suit l'architecture hybride de XNU, combinant trois composants principaux :

### 1. Mach (Microkernel)
- Gestion des tâches et threads
- Communication inter-processus (IPC) via ports Mach
- Gestion de la mémoire virtuelle

### 2. BSD (Couche Unix)
- Système de fichiers virtuel (VFS)
- Gestion des processus
- Appels système Unix (open, close, read, write, fork, execve)

### 3. IOKit (Framework I/O)
- Registre des périphériques
- Gestion des drivers
- Services I/O (Keyboard, Display, Storage)

## Structure du Projet

```
NoyauxKernel/
├── kernel/
│   ├── main.c              # Point d'entrée principal
│   ├── kernel.h             # En-têtes principaux
│   ├── kernel.c             # Fonctions utilitaires
│   ├── console.c             # Gestion de la console VGA
│   ├── mach/                # Microkernel Mach
│   ├── bsd/                 # Couche BSD
│   ├── iokit/               # Framework I/O
│   ├── arch/                # Code spécifique à l'architecture
│   │   ├── gdt.c/h          # Global Descriptor Table
│   │   ├── idt.c/h          # Interrupt Descriptor Table
│   │   ├── isr.s            # Interrupt Service Routines
│   │   ├── interrupts.c/h   # Gestion des interruptions
│   │   └── memory.c/h       # Gestion de la mémoire
│   └── security/            # Module de sécurité
│       ├── secure_boot.c/h  # Secure Boot
│       ├── secure_enclave.c/h # Secure Enclave
│       ├── aes.c/h          # AES Hardware Engine
│       └── data_protection.c/h # Data Protection
├── scripts/                 # Scripts utilitaires
│   └── run.sh              # Script de lancement QEMU
├── bootloader.s             # Bootloader Multiboot
├── linker.ld               # Script de linkage
├── Makefile                # Script de compilation
└── README.md               # Documentation
```

## Compilation

### Prérequis

- `gcc` ou cross-compilateur x86 (`x86_64-elf-gcc`)
- `nasm` (assembleur)
- `ld` (linker)
- `make`

### Installation des outils (macOS)

```bash
brew install x86_64-elf-gcc x86_64-elf-binutils nasm qemu
```

### Compiler le noyau

```bash
make
```

Cela générera `kernel.bin`, le binaire du noyau.

### Nettoyer

```bash
make clean
```

## Exécution

### Option 1: Version de test (recommandé)

```bash
./test_kernel
```

### Option 2: QEMU

```bash
make run
```

ou

```bash
./scripts/run.sh
```

## Fonctionnalités

### Implémentées
- GDT (Global Descriptor Table)
- IDT (Interrupt Descriptor Table)
- Gestion des interruptions
- Gestion de la mémoire
- Console VGA
- Mach: Tâches, threads, IPC
- BSD: Processus, VFS, appels système
- IOKit: Registre, services, drivers
- Secure Boot
- Secure Enclave
- AES Hardware Engine
- Data Protection (FileVault)

### À implémenter
- Scheduler de threads
- Gestion complète de la pagination
- Système de fichiers réel
- Support réseau
- Gestion des permissions
- Support multi-processeurs

## Notes

Ce projet est une implémentation éducative et simplifiée. Le vrai noyau XNU d'Apple est beaucoup plus complexe et contient des millions de lignes de code. Ce projet sert de base pour comprendre les concepts fondamentaux des systèmes d'exploitation.

## Licence

Ce projet est fourni à des fins éducatives.

## Auteur

Projet éducatif pour comprendre l'architecture des systèmes d'exploitation.
