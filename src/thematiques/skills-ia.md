---
marp: true
theme: default
paginate: true
title: Skills IA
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
  display: flex;
  flex-direction: column;
  justify-content: center;
}

section.lead h1 {
  margin-bottom: 24px;
}

section.lead p {
  font-size: 22px;
  font-family: var(--font-code);
}

strong {
  color: var(--color-accent);
  font-weight: 700;
}
</style>

<!-- _class: lead -->

# Skills IA

Installer, mettre à jour et écrire des compétences pour les agents IA.

---

## Comprendre les skills

Un **skill** regroupe des instructions spécialisées dans un fichier `SKILL.md`, avec éventuellement des scripts, des références et des modèles.
L’agent charge les instructions lorsqu’une tâche correspond à sa description.
Ce n’est ni un modèle à entraîner, ni un serveur MCP.

**Prérequis :** un agent compatible et une version récente de [GitHub CLI](https://cli.github.com/) intégrant `gh skill` (fonctionnalité en aperçu).
Syntaxe vérifiée avec `gh` 2.106.0, le 13 décembre 2026 :

```shell
gh --version
gh skill --help
gh auth login
```

Si la commande est inconnue, mettre à jour **GitHub CLI** via son gestionnaire de paquets ; `gh extension upgrade --all` ne met pas à jour les skills.

---

## Rechercher et installer avec gh

Depuis le dépôt de travail, rechercher puis examiner un skill :

```shell
gh skill search documentation
gh skill preview github/awesome-copilot documentation-writer
gh skill install github/awesome-copilot documentation-writer --agent github-copilot --scope project
gh skill list
```

- `--scope project` : limité au projet (valeur par défaut).
- `--scope user` : disponible pour l’utilisateur dans ses projets.
- `--agent claude-code` ou `--agent codex` : choisir un autre hôte.
- `--pin <SHA-complet>` : épingler une révision vérifiée.

Lire **aussi les scripts et ressources** avant installation ; `preview` n’est pas un audit de sécurité. Vérifier la licence et les prérequis.

---

## Mettre à jour les skills avec gh

```shell
gh skill list
gh skill update --dry-run
gh skill update documentation-writer
gh skill update --all
```

- `--dry-run` : consulter les mises à jour sans modifier les fichiers.
- Un nom : cibler un skill ; sans argument : confirmation interactive.
- `--all` : mettre à jour sans confirmation, aux portées projet et utilisateur.
- Les skills épinglés sont ignorés ; `gh skill update documentation-writer --unpin` retire volontairement l’épinglage.
- Les copies manuelles sans métadonnées GitHub sont ignorées avec `--all` ; les réinstaller avec `gh skill install` pour suivre leur source.

Sauvegarder les adaptations locales avant toute mise à jour. **`--force` écrase les fichiers modifiés.** Relire les changements et retester dans l’agent.

---

## Dépôts de référence

- [anthropics/skills](https://github.com/anthropics/skills) : exemples Anthropic, traitement de documents (PDF, Word, Excel, PowerPoint), création de skills.
- [github/awesome-copilot](https://github.com/github/awesome-copilot/tree/main/skills) : collection communautaire pour Copilot, documentation, développement et automatisation.
- [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) : bonnes pratiques React, Next.js, conception web et performances.
- [openai/skills](https://github.com/openai/skills) : catalogue historique pour Codex, **déprécié** ; consulter désormais [openai/plugins](https://github.com/openai/plugins).

Ce sont des points de départ, pas une garantie de fiabilité : vérifier chaque skill, sa maintenance, sa licence et sa compatibilité avec l’agent.

---

## Écrire un skill : structure

Un dossier par compétence, avec un nom identique au champ `name` :

```text
skills/
└── relire-documentation/
    ├── SKILL.md
    ├── references/   (facultatif : documentation détaillée)
    ├── scripts/      (facultatif : automatisation)
    └── assets/       (facultatif : modèles et ressources)
```

- **`name`** obligatoire : 1 à 64 caractères, minuscules, chiffres et tirets ; ni tiret initial/final, ni doubles tirets.
- **`description`** obligatoire : 1 à 1 024 caractères ; préciser l’objectif **et quand déclencher** le skill.
- Corps Markdown : étapes, entrées attendues, résultat et limites.
- Référencer les fichiers par chemins relatifs ; documenter les dépendances.

Format officiel : [spécification Agent Skills](https://agentskills.io/specification).

---

## Exemple minimal de SKILL.md

Dans `skills/relire-documentation/SKILL.md` :

```markdown
---
name: relire-documentation
description: >-
  Relit une documentation en français et repère les ambiguïtés.
  À utiliser pour une demande de relecture de README ou de guide.
---

# Relire une documentation

1. Demander le fichier à relire s’il n’est pas indiqué.
2. Vérifier la clarté, les prérequis et la cohérence des exemples.
3. Signaler les liens non vérifiés sans inventer leur contenu.
4. Rendre une liste de corrections avec les passages concernés.
5. Ne modifier aucun fichier sans accord explicite.
```

---

## Tester et partager son skill

1. Garder une tâche précise et des instructions courtes ; déplacer les détails dans `references/`.
2. Installer la copie locale pour l’agent choisi :

```shell
gh skill install . relire-documentation --from-local --agent github-copilot --scope project
```

3. Ouvrir une nouvelle session de l’agent ; tester une demande pertinente, une demande sans rapport et une entrée manquante.
4. Contrôler le résultat attendu, les erreurs et l’absence d’actions non autorisées ; tester les scripts séparément.
5. Versionner le dossier source et sa licence ; ne jamais y inclure de secrets.

Un skill peut faire exécuter des commandes : limiter les permissions et demander confirmation avant toute opération destructive.

Références : [manuel gh skill](https://cli.github.com/manual/gh_skill) · [skills pour Copilot CLI](https://docs.github.com/copilot/how-tos/copilot-cli/customize-copilot/add-skills).
