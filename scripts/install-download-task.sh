#!/usr/bin/env bash
set -euo pipefail

command -v python3 >/dev/null
command -v crontab >/dev/null
default="$HOME/dev/cheatsheets"
read -r -p "Dossier de destination des PDF [$default] : " destination
destination="${destination:-$default}"
mkdir -p -- "$destination"
destination="$(cd -- "$destination" && pwd)"
script="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/download-pdfs.py"
[[ -f "$script" ]] || { echo "Script de récupération introuvable : $script" >&2; exit 1; }

# Cron interprète les pourcentages même entre guillemets.
if [[ "$destination$script" == *%* || "$destination$script" == *$'\n'* ]]; then
    echo "Les chemins ne doivent contenir ni pourcentage ni saut de ligne." >&2
    exit 1
fi
quote() { printf "'%s'" "${1//\'/\'\\\'\'}"; }
python="$(command -v python3)"
job="0 8 * * * $(quote "$python") $(quote "$script") $(quote "$destination") # cheatsheets-pdf"
existing="$(crontab -l 2>/dev/null || true)"
{ printf '%s\n' "$existing" | sed '/# cheatsheets-pdf$/d'; printf '%s\n' "$job"; } | crontab -
echo "Tâche quotidienne installée à 08 h. Destination : $destination"
