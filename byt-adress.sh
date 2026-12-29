#!/usr/bin/env bash
# Byter webbadress överallt. Exempel: bash byt-adress.sh richardohrvall.com
set -euo pipefail
cd "$(dirname "$0")"
ny="${1:?Ange adressen, till exempel: bash byt-adress.sh richardohrvall.com}"
ny="${ny#https://}"; ny="${ny%/}"
gammal="$(sed -n 's#^webbadress: "https://\(.*\)"#\1#p' delat/format.yml)"
for f in delat/format.yml sv/_quarto.yml en/_quarto.yml sv/cv.qmd en/cv.qmd; do
  sed "s#${gammal//./\\.}#$ny#g" "$f" > "$f.ny" && mv "$f.ny" "$f"
done
sed -E "s#https://[^/ ]+/#https://$ny/#" netlify/_redirects > netlify/r.ny && mv netlify/r.ny netlify/_redirects
echo "Bytte $gammal mot $ny. Bygg om med: bash bygg.sh"
