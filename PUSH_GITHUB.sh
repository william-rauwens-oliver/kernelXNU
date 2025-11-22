#!/bin/bash

echo "🚀 Push vers GitHub"
echo ""

if ! git remote get-url origin > /dev/null 2>&1; then
    echo "❌ Remote 'origin' non configuré"
    echo "Exécutez d'abord:"
    echo "  git remote add origin https://github.com/william-rauwens-oliver/NoyauxKernel.git"
    exit 1
fi

echo "Vérification du repository GitHub..."
if ! git ls-remote origin > /dev/null 2>&1; then
    echo "❌ Le repository n'existe pas encore sur GitHub"
    echo ""
    echo "📋 Créez-le d'abord:"
    echo "1. Allez sur: https://github.com/new"
    echo "2. Nom: NoyauxKernel"
    echo "3. Description: Noyau XNU-like - Implémentation éducative"
    echo "4. NE PAS cocher 'Initialize with README'"
    echo "5. Cliquez sur 'Create repository'"
    echo ""
    echo "Ensuite, relancez ce script"
    exit 1
fi

echo "✅ Repository trouvé!"
echo "📤 Push du code..."
git push -u origin main

if [ $? -eq 0 ]; then
    echo ""
    echo "🎉 Code poussé avec succès!"
    echo "🌐 Voir sur: https://github.com/william-rauwens-oliver/NoyauxKernel"
else
    echo ""
    echo "❌ Erreur lors du push"
    exit 1
fi

