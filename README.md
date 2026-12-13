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

## Récupérer les PDF à jour

Le [flux RSS](https://tiogars.github.io/cheatsheets/rss.xml) énumère tous les PDF, leurs liens de téléchargement et leurs dates de mise à jour. Les scripts téléchargent les documents absents ou plus récents que leur copie locale, sans supprimer les autres fichiers. La date du fichier téléchargé correspond à celle du flux. Un téléchargement interrompu ou une réponse qui n’est pas un PDF ne remplace pas la copie existante.

### Linux

Prérequis : Python 3 ; Bash et `crontab` pour la tâche planifiée. Depuis la racine du dépôt :

```shell
python3 scripts/download-pdfs.py "$HOME/dev/cheatsheets"
bash scripts/install-download-task.sh
```

### Windows

Prérequis : Windows PowerShell 5.1 ou PowerShell 7 et le Planificateur de tâches. Depuis la racine du dépôt, dans PowerShell :

```powershell
.\scripts\download-pdfs.ps1 -Destination "$HOME\dev\cheatsheets"
.\scripts\install-download-task.ps1
```

Si votre politique PowerShell bloque les scripts téléchargés, examinez-les puis utilisez `Unblock-File` sur ces fichiers, conformément à la politique de votre organisation.

Sous Windows, le récupérateur utilise directement `https://cheatsheets.tiogars.fr/rss.xml` et convertit les anciens liens GitHub Pages vers ce domaine HTTPS. Cela évite la redirection HTTPS vers HTTP de l’ancien domaine, refusée par PowerShell 7, sans autoriser les redirections non sécurisées.

Les dossiers synchronisés par OneDrive sont pris en charge : leurs fichiers ne sont pas confondus avec des liens symboliques, qui restent refusés.

Les journaux Windows sont ajoutés à `%LOCALAPPDATA%\Cheatsheets\logs\download-pdfs.log`, indépendamment du dossier de destination des PDF. Ils indiquent la version de PowerShell, le flux, les téléchargements, les fichiers déjà à jour, le bilan et les erreurs avec leur emplacement. Le paramètre `-LogPath` du récupérateur permet de choisir un autre fichier journal. Une erreur conserve un code de sortie non nul pour le Planificateur.

Pour appliquer une correction à une installation existante, remplacez le récupérateur dans le dossier permanent utilisé par la tâche. Vous pouvez réinstaller la tâche avec `.\scripts\install-download-task.ps1 -Destination "C:\Mon dossier\Cheatsheets"` en conservant votre destination. La création de la tâche ne télécharge pas immédiatement les fichiers : pour lancer la récupération et consulter le résultat :

```powershell
Start-ScheduledTask -TaskName 'Cheatsheets-PDF'
Get-ScheduledTaskInfo -TaskName 'Cheatsheets-PDF'
Get-Content "$env:LOCALAPPDATA\Cheatsheets\logs\download-pdfs.log" -Tail 60
```

Attendez la fin de l’exécution avant de lire `LastTaskResult` : `0` indique une réussite, `1` une erreur à examiner dans le journal. La tâche doit rester dans un dossier permanent et une session doit être ouverte pour qu’elle s’exécute.

Sans paramètre, les récupérateurs utilisent le sous-dossier `dev/cheatsheets` du dossier personnel. Chaque installateur demande le dossier de destination et propose ce même emplacement par défaut (Entrée pour accepter). Il transmet le chemin choisi au récupérateur et crée une tâche quotidienne à **08 h**, en remplaçant sa propre tâche si elle existe déjà. Sous Windows, la tâche s’exécute avec les droits de l’utilisateur et nécessite une session ouverte ; une exécution manquée est rattrapée dès que possible.

Vous pouvez aussi récupérer les scripts sans cloner le dépôt depuis [le dossier publié](https://tiogars.github.io/cheatsheets/scripts/download-pdfs.py) : les quatre fichiers sont disponibles sous `https://tiogars.github.io/cheatsheets/scripts/` (`download-pdfs.py`, `download-pdfs.ps1`, `install-download-task.sh`, `install-download-task.ps1`). Enregistrez le récupérateur et son installateur dans le **même dossier permanent** : la tâche utilise leur chemin absolu. Les PDF peuvent être stockés ailleurs, y compris dans un chemin contenant des espaces. Sous Linux, les chemins contenant `%` ou un saut de ligne ne sont pas acceptés par l’installateur.

Pour désinstaller : retirez la ligne marquée `# cheatsheets-pdf` avec `crontab -e` sous Linux, ou exécutez `Unregister-ScheduledTask -TaskName 'Cheatsheets-PDF' -Confirm:$false` sous Windows.

### Mettre à jour le RSS

Après toute modification des sources, exécutez **`make build`** : les exports et `dist/rss.xml` sont régénérés ensemble. Pour régénérer uniquement le flux à partir de PDF déjà générés, exécutez **`make rss`** (ou `node scripts/update-rss.js`).

Les dates proviennent de la dernière modification Git de chaque thématique ou des fichiers communs qui influencent les PDF (`scripts/build.js`, `scripts/print.css`, `package.json`, `pnpm-lock.yaml`). Utilisez un historique Git complet (`git fetch --unshallow` pour un clone superficiel) et versionnez les modifications avant la génération destinée à la publication. Une nouvelle source non encore versionnée utilise sa date de modification locale. GitHub Actions récupère automatiquement l’historique complet et publie le RSS avec les PDF à chaque déploiement.

### Autres commandes

| Commande | Description |
| --- | --- |
| `make serve` | Lance le serveur de développement Marp sur le port 8083. |
| `make install-task` | Installe la tâche quotidienne de téléchargement des PDF avec l’installateur adapté au système (`DEST="dossier"` pour éviter la question sur la destination). |
| `make rss` | Régénère le flux RSS à partir des PDF de `dist/`. |
| `make format` | Formate les sources Markdown des présentations. |
| `make clean` | Supprime le répertoire `dist/`. |
| `make help` | Affiche les commandes disponibles. |

## Contribuer

Les fiches sont dans [`src/thematiques/`](src/thematiques/), au format Markdown compatible avec Marp. Après modification, exécutez `make build` pour vérifier la génération. Pour ajouter une thématique, créez son fichier Markdown dans ce répertoire et ajoutez ses liens à la page d’accueil [`src/index.html`](src/index.html).

Vous pouvez proposer une amélioration par pull request ou [signaler un problème](https://github.com/tiogars/cheatsheets/issues).

## Publication

Le workflow [Publish presentation](https://github.com/tiogars/cheatsheets/actions/workflows/publish.yml) génère les fiches puis déploie `dist/` sur GitHub Pages lors d’un push sur `main` ou d’un lancement manuel. Le premier badge indique l’état de ce workflow complet ; le second indique l’état du déploiement dans l’environnement `github-pages`.
