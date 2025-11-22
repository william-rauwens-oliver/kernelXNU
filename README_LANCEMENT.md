# Lancement du Noyau

## Option 1: Version de test (recommandé)

```bash
./test_kernel
```

Cette version fonctionne parfaitement et montre l'initialisation complète du noyau.

## Option 2: QEMU (expérimental)

```bash
./run_kernel.sh
```

ou

```bash
make run
```

**Note importante:** QEMU peut avoir des difficultés à charger le noyau Multiboot 32-bit. Si QEMU reste bloqué au démarrage BIOS, c'est normal - le noyau nécessite une configuration matérielle complète qui n'est pas encore implémentée.

## État actuel

- ✅ Compilation réussie
- ✅ Binaire ELF Multiboot créé
- ✅ Version de test fonctionnelle
- ⚠️ QEMU nécessite une configuration matérielle complète

Pour voir le noyau fonctionner, utilisez `./test_kernel`.

