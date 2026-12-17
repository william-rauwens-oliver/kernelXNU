# kernelXNU

Prototype de système mobile en Swift pour ARM64. Le noyau autonome démarre dans QEMU. Une application iOS permet de tester la même interface tactile sur iPhone 17.

<p align="center">
  <img src="Mobile/Preview/home.png" width="27%" alt="Écran d’accueil avec horloge UTC et quatre outils">
  <img src="Mobile/Preview/calculator.png" width="27%" alt="Calculatrice entière">
  <img src="Mobile/Preview/palette.png" width="27%" alt="Choix du thème">
</p>

Ces captures proviennent du noyau en cours d’exécution dans QEMU. Le paysage et la police sont dessinés en Swift dans un tampon de 402 × 874 pixels.

## Essayer sur iPhone 17

Ouvrir [Mobile/KernelPhone.xcodeproj](Mobile/KernelPhone.xcodeproj) avec Xcode, sélectionner le schéma **KernelPhone**, choisir le simulateur **iPhone 17** et appuyer sur **⌘R**. Le projet est déjà généré. XcodeGen sert uniquement à le régénérer après modification de [project.yml](Mobile/project.yml).

Pour un iPhone physique, choisir son équipe de signature dans *Signing & Capabilities* et un identifiant d’application disponible. L’application fonctionne dans iOS et utilise son noyau. Le [démarrage sécurisé de l’iPhone](https://support.apple.com/fr-fr/guide/security/secb3000f149/web) vérifie la signature du noyau par Apple. Ce projet ne fournit aucune image à flasher.

## Démarrer le noyau autonome sur Mac

Prévoir Git, Python 3, Xcode et QEMU avec le périphérique ramfb. La configuration testée utilise QEMU 10.0.2 et Swift 6.2.3 de Swift.org. Le script télécharge le paquet officiel de 1,73 Go, vérifie son empreinte et sa signature, puis extrait les outils dans `build/swift/` sans changer Xcode.

```sh
git clone --recurse-submodules --shallow-submodules https://github.com/william-rauwens-oliver/kernelXNU.git
cd kernelXNU
brew install qemu
./Mobile/setup-swift.sh
make mobile-run
```

Dans un clone existant, initialiser les sources Apple avec `git submodule update --init --depth 1`. Une chaîne Swift déjà installée peut être utilisée avec `make mobile-run TOOLS=/chemin/vers/usr/bin/` si elle fournit Embedded Swift pour ARM64 ELF, Clang et ld.lld.

Cliquer sur les icônes ou utiliser le terminal qui a lancé QEMU.

| Écran | Commandes |
| --- | --- |
| Accueil | `1` chrono, `2` calculatrice, `3` thèmes, `4` infos |
| Chrono | Espace pour démarrer ou suspendre, `r` pour remettre à zéro |
| Calculatrice | Chiffres, `+`, `-`, `*`, `/`, `=`, `c` pour effacer |
| Thèmes | `1` Aurore, `2` Lagon, `3` Iris |
| Navigation | `h` accueil, `l` veille, clic pour réveiller |

La calculatrice accepte huit chiffres et effectue des divisions entières. Le chrono affiche les minutes modulo 100. L’état reste en mémoire pendant la session.

## Architecture et limites

- [Mobile/ARM64](Mobile/ARM64) contient le démarrage EL1, la table de traduction mémoire, les pilotes de console série PL011, d’horloge PL031, d’écran RAMFB et de tablette VirtIO, ainsi que la boucle principale Embedded Swift.
- [Mobile/Core](Mobile/Core) regroupe les interactions et le rendu partagés. [Mobile/iPhone](Mobile/iPhone) convertit les gestes iOS en coordonnées et présente le tampon de pixels dans SwiftUI.
- [Vendor/xnu](https://github.com/apple-oss-distributions/xnu/tree/f6217f891ac0bb64f3d375211650a4c1ff8ca1ea) référence XNU 12377.1.9 sans modification. Le pilote vidéo compile avec les définitions Apple de [boot_args et Boot_Video](https://github.com/apple-oss-distributions/xnu/blob/f6217f891ac0bb64f3d375211650a4c1ff8ca1ea/pexpert/pexpert/arm64/boot.h), dans la variante à ligne de commande fixe. Le noyau Swift est indépendant. Il ne compile ni Mach, ni BSD, ni IOKit.
- La carte virtuelle QEMU `virt` utilise un seul cœur et 128 Mio de RAM. Les outils partagent un espace mémoire et une boucle de traitement par scrutation. Il manque notamment l’isolation des processus, le stockage persistant, les pilotes de l’iPhone et la téléphonie.
- Le prototype historique x86 32 bits reste dans [kernel](kernel) avec ses commandes de compilation d’origine.

## Tests

```sh
make mobile         # Produit build/mobile/phone.elf
make mobile-test    # Vérifie le code Swift commun sur l’hôte
make mobile-smoke   # Démarre QEMU, injecte des clics et capture les écrans
xcodebuild -project Mobile/KernelPhone.xcodeproj -scheme KernelPhone \
  -destination 'platform=iOS Simulator,name=iPhone 17' test
```

Le test QEMU utilise les captures PNG et le protocole QMP. Les images produites se trouvent dans `build/mobile/`. Le test iOS vérifie par gestes le calcul de 2 + 3, le changement de thème et la sortie de veille.
