#!/bin/bash
# Grafiki README: każdy <nazwa>.html w tym folderze staje się ../<nazwa>.png.
# Użycie: ./render.sh [nazwa ...]   Wysokość planszy (domyślnie 620) z <body data-h="640">.
# shortcut: przeglądarka z Playwrighta na macOS; gdzie indziej podaj ją w zmiennej PRZEGLADARKA.
set -euo pipefail
cd "$(dirname "$0")"
P=${PRZEGLADARKA:-$(ls -d "$HOME"/Library/Caches/ms-playwright/chromium_headless_shell-*/*/chrome-headless-shell 2>/dev/null | tail -1)}
[ -x "$P" ] || { echo "ERROR: brak przeglądarki, uruchom: npx playwright install chromium"; exit 1; }
[ $# -gt 0 ] || set -- $(ls *.html | sed 's/\.html$//')
for n in "$@"; do
  h=$(sed -n 's/.*data-h="\([0-9]*\)".*/\1/p' "$n.html" | head -1)
  "$P" --screenshot="$PWD/../$n.png" --window-size="1600,${h:-620}" --hide-scrollbars --allow-file-access-from-files --virtual-time-budget=3000 "file://$PWD/$n.html" 2>/dev/null
  echo "$n.png $(sips -g pixelWidth -g pixelHeight "../$n.png" | awk '/pixel/{printf "%s ",$2}')"
done
