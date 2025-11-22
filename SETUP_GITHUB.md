# Instructions pour créer le repository GitHub

## 1. Créer le repository sur GitHub

1. Allez sur https://github.com/new
2. Nom du repository: `NoyauxKernel` (ou un nom de votre choix)
3. Description: "Noyau XNU-like - Implémentation éducative d'un noyau inspiré d'iOS/iPadOS"
4. Choisissez Public ou Private
5. **NE PAS** cocher "Initialize with README" (on a déjà un README)
6. Cliquez sur "Create repository"

## 2. Connecter le repository local à GitHub

Après avoir créé le repository, GitHub vous donnera des commandes. Utilisez celles-ci :

```bash
git remote add origin https://github.com/VOTRE_USERNAME/NoyauxKernel.git
git branch -M main
git push -u origin main
```

Remplacez `VOTRE_USERNAME` par votre nom d'utilisateur GitHub.

## 3. Alternative avec SSH

Si vous préférez utiliser SSH :

```bash
git remote add origin git@github.com:VOTRE_USERNAME/NoyauxKernel.git
git branch -M main
git push -u origin main
```

## 4. Vérification

Après le push, vérifiez que tout est bien en ligne :

```bash
git remote -v
git status
```

## Tags et Releases (optionnel)

Pour créer une release :

```bash
git tag -a v1.0.0 -m "Version 1.0.0 - Noyau XNU-like fonctionnel"
git push origin v1.0.0
```

Ensuite, allez sur GitHub > Releases > Draft a new release pour créer une release officielle.

