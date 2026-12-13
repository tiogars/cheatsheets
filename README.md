# Cheatsheets

[![État de la génération et de la publication](https://github.com/tiogars/cheatsheets/actions/workflows/publish.yml/badge.svg?branch=main)](https://github.com/tiogars/cheatsheets/actions/workflows/publish.yml)
[![État du déploiement GitHub Pages](https://img.shields.io/github/deployments/tiogars/cheatsheets/github-pages?label=d%C3%A9ploiement)](https://github.com/tiogars/cheatsheets/deployments/activity_log?environment=github-pages)

Des fiches de référence en français sur les outils, langages et plateformes de développement. Chaque thématique est proposée sous forme de présentation HTML et de fichiers PDF et PowerPoint téléchargeables.

**[Consulter les fiches en ligne](https://tiogars.github.io/cheatsheets/)**

## Utilisation locale

### Prérequis

- Node.js 20 ou plus récent et Corepack, pour utiliser pnpm.
- Un navigateur Chromium, Chrome, Edge ou Firefox installé, nécessaire à l’export PDF et PowerPoint par Marp.
- Make.

### Installation et génération

Depuis la racine du dépôt :

```shell
make install
make build
```

La génération crée le répertoire `dist/`, avec la page d’accueil et les fichiers HTML, PDF et PPTX de chaque thématique. Ouvrez `dist/index.html` pour parcourir les fiches générées.

### Autres commandes

| Commande | Description |
| --- | --- |
| `make serve` | Lance le serveur de développement Marp sur le port 8083. |
| `make format` | Formate les sources Markdown des présentations. |
| `make clean` | Supprime le répertoire `dist/`. |
| `make help` | Affiche les commandes disponibles. |

## Contribuer

Les fiches sont dans [`src/thematiques/`](src/thematiques/), au format Markdown compatible avec Marp. Après modification, exécutez `make build` pour vérifier la génération. Pour ajouter une thématique, créez son fichier Markdown dans ce répertoire et ajoutez ses liens à la page d’accueil [`src/index.html`](src/index.html).

Vous pouvez proposer une amélioration par pull request ou [signaler un problème](https://github.com/tiogars/cheatsheets/issues).

## Publication

Le workflow [Publish presentation](https://github.com/tiogars/cheatsheets/actions/workflows/publish.yml) génère les fiches puis déploie `dist/` sur GitHub Pages lors d’un push sur `main` ou d’un lancement manuel. Le premier badge indique l’état de ce workflow complet ; le second indique l’état du déploiement dans l’environnement `github-pages`.
