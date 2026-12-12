---
marp: true
theme: default
paginate: true
title: PowerShell
---

<style>
@import url('https://fonts.googleapis.com/css2?family=Noto+Sans+JP:wght@400;700&family=Fira+Code:wght@400;500;700&display=swap');

:root {
  --color-background: #0d1117;
  --color-foreground: #c9d1d9;
  --color-heading: #58a6ff;
  --color-accent: #7ee787;
  --color-code-bg: #161b22;
  --color-border: #30363d;
  --font-default: 'Noto Sans JP', 'Hiragino Kaku Gothic ProN', 'Meiryo', sans-serif;
  --font-code: 'Fira Code', 'Consolas', 'Monaco', monospace;
}

section {
  background-color: var(--color-background);
  color: var(--color-foreground);
  font-family: var(--font-default);
  font-weight: 400;
  box-sizing: border-box;
  border-left: 4px solid var(--color-accent);
  position: relative;
  line-height: 1.6;
  font-size: 20px;
  padding: 56px;
}

h1, h2, h3, h4, h5, h6 {
  font-weight: 700;
  color: var(--color-heading);
  margin: 0;
  padding: 0;
  font-family: var(--font-code);
}

h1 {
  font-size: 52px;
  line-height: 1.3;
  text-align: left;
}

h1::before {
  content: '# ';
  color: var(--color-accent);
}

h2 {
  font-size: 38px;
  margin-bottom: 40px;
  padding-bottom: 12px;
  border-bottom: 2px solid var(--color-border);
}

h2::before {
  content: '## ';
  color: var(--color-accent);
}

ul, ol {
  padding-left: 32px;
}

li {
  margin-bottom: 10px;
}

li::marker {
  color: var(--color-accent);
}

table {
  font-size: 18px;
  border-collapse: collapse;
}

th, td {
  border: 1px solid var(--color-border);
  padding: 8px 12px;
}

th {
  color: var(--color-heading);
  font-family: var(--font-code);
}

pre {
  background-color: var(--color-code-bg);
  border: 1px solid var(--color-border);
  border-radius: 6px;
  padding: 16px;
  overflow-x: auto;
  font-family: var(--font-code);
  font-size: 16px;
  line-height: 1.5;
}

code {
  background-color: var(--color-code-bg);
  color: var(--color-accent);
  padding: 2px 6px;
  border-radius: 3px;
  font-family: var(--font-code);
  font-size: 0.9em;
}

pre code {
  background-color: transparent;
  padding: 0;
  color: var(--color-foreground);
}

section.lead {
  border-left: 4px solid var(--color-accent);
  display: flex;
  flex-direction: column;
  justify-content: center;
}

section.lead h1 {
  margin-bottom: 24px;
}

section.lead p {
  font-size: 22px;
  color: var(--color-foreground);
  font-family: var(--font-code);
}

strong {
  color: var(--color-accent);
  font-weight: 700;
}
</style>

<!-- _class: lead -->

# PowerShell

Explorer les commandes, manipuler des objets et automatiser des tâches.

---

## PowerShell : découvrir

Documentation : [Microsoft Learn](https://learn.microsoft.com/fr-fr/powershell/)

**Prérequis :** PowerShell 7 installé sur Windows, macOS ou Linux.
Lancer `pwsh`, puis consulter la version et l'aide :

```powershell
$PSVersionTable.PSVersion
Get-Command -Verb Get -Noun ChildItem
Get-Help Get-ChildItem -Examples
Get-ChildItem | Get-Member
```

`Get-Member` décrit les propriétés et méthodes des objets reçus.

---

## PowerShell : fichiers et dossiers

Depuis un dossier contenant `notes.txt` :

```powershell
Get-Location
Get-ChildItem -File
Get-Content -Path ./notes.txt
Copy-Item -Path ./notes.txt -Destination ./notes-copie.txt
```

`Copy-Item` crée une copie ; adapter les chemins au contexte.
Pour changer de dossier, utiliser `Set-Location -Path ./dossier`.

---

## PowerShell : pipeline d'objets

Filtrer, trier et sélectionner les propriétés des fichiers :

```powershell
Get-ChildItem -File |
  Where-Object { $_.Length -gt 1KB } |
  Sort-Object -Property Length -Descending |
  Select-Object -First 5 -Property Name, Length
```

Le pipeline transmet des objets ; `$_` représente l'objet courant.
`1KB` correspond à 1 024 octets.

---

## PowerShell : variables et boucles

```powershell
$noms = @('Alice', 'Bob')
foreach ($nom in $noms) {
  if ($nom -eq 'Alice') {
    "Bonjour, $nom !"
  }
}
```

Les guillemets doubles interpolent les variables ; les guillemets simples
conservent le texte littéral. `-eq` compare les valeurs.

---

## PowerShell : scripts et erreurs

Enregistrer le script suivant dans `bonjour.ps1` :

```powershell
param([string]$Nom = 'monde')
try {
  "Bonjour, $Nom !"
} catch {
  Write-Error "Erreur : $_"
}
```

L'exécuter avec `./bonjour.ps1 -Nom Alice`. Sous Windows, la stratégie
d'exécution peut empêcher les scripts : consulter `Get-ExecutionPolicy -List`.
`catch` intercepte les erreurs bloquantes ; utiliser `-ErrorAction Stop`
pour rendre bloquante une erreur non bloquante d'une commande.
