---
marp: true
theme: default
paginate: true
title: Mise à jour Windows
---

<style>
@import url('https://fonts.googleapis.com/css2?family=Noto+Sans+JP:wght@400;700&family=Fira+Code:wght@400;500;700&display=swap');

section {
  background-color: #0d1117;
  color: #c9d1d9;
  font-family: 'Noto Sans JP', sans-serif;
  border-left: 4px solid #7ee787;
  line-height: 1.6;
  font-size: 20px;
  padding: 56px;
}

h1, h2 { color: #58a6ff; font-family: 'Fira Code', monospace; }
h1 { font-size: 52px; }
h2 { font-size: 38px; border-bottom: 2px solid #30363d; }
h1::before { content: '# '; color: #7ee787; }
h2::before { content: '## '; color: #7ee787; }
li { margin-bottom: 10px; }
li::marker, strong { color: #7ee787; }
pre { background: #161b22; border: 1px solid #30363d; padding: 16px; font-size: 16px; }
code { color: #7ee787; }
pre code { color: #c9d1d9; }
section.lead { display: flex; flex-direction: column; justify-content: center; }
</style>

<!-- _class: lead -->

# Mise à jour Windows

Windows Update, applications et vérifications.

---

## 1. Avant de commencer

- Sauvegarder les données, fermer les applications et brancher le PC.
- Prévoir du temps, une connexion Internet et les redémarrages.
- Sur un poste professionnel, suivre les consignes informatiques : certaines mises à jour sont gérées par l'organisation.
- Utiliser une version de Windows encore prise en charge : le support standard de Windows 10 a pris fin le 14 octobre 2025.

---

## 2. Windows Update

1. Ouvrir **Paramètres → Windows Update** (Windows 11) ou **Paramètres → Mise à jour et sécurité → Windows Update** (Windows 10).
2. Rechercher les mises à jour, les installer, puis redémarrer si demandé.
3. Rechercher à nouveau jusqu'à ce qu'il n'y ait plus de mise à jour proposée.
4. Examiner les mises à jour facultatives, notamment les pilotes, avant de les installer.

L'accès aux paramètres ne nécessite pas systématiquement d'être administrateur ; certaines installations ou stratégies peuvent l'exiger.

---

## 3. Applications avec winget

Ouvrir **Terminal** ou **PowerShell** normalement, sans administrateur :

```powershell
winget --version
winget source update
winget upgrade
```

`winget upgrade` liste les mises à jour disponibles. Si `winget` manque, installer ou mettre à jour **Programme d'installation d'application** depuis le Microsoft Store, selon les règles de l'organisation.

---

## 4. Installer les mises à jour

Après avoir vérifié la liste :

```powershell
winget upgrade --all
```

Pour une application précise, utiliser son identifiant affiché par `winget upgrade` :

```powershell
winget upgrade --id <identifiant> --exact
```

Remplacer `<identifiant>` par l'identifiant réel. Certaines installations demandent une confirmation ou des droits administrateur : accepter l'invite UAC si autorisé, ou relancer le terminal en administrateur uniquement si nécessaire.

---

## 5. Terminer et vérifier

- Mettre à jour les applications du Microsoft Store via **Bibliothèque → Obtenir les mises à jour** ; vérifier aussi les applications et outils non gérés par winget.
- Les versions inconnues, paquets épinglés ou applications absentes de la liste peuvent nécessiter une mise à jour manuelle.
- Pour les pilotes et micrologiciels, privilégier Windows Update ou l'outil officiel du fabricant ; suivre ses instructions et garder le PC branché.
- Redémarrer si nécessaire, puis contrôler Windows Update et relancer `winget upgrade`.

Documentation : [Windows Update](https://support.microsoft.com/fr-fr/windows/windows-update-faq-8a903416-6f45-0718-fbee-375e92dddeb2) · [winget upgrade](https://learn.microsoft.com/fr-fr/windows/package-manager/winget/upgrade)

Ressources complémentaires : [Cheat Sheet — Windows](https://www.cheatsheet.fr/category/windows/)
