#!/usr/bin/env bash
# Bygger hela sidan till _site/. Fungerar i Git Bash på Windows, på Mac och på Linux.
set -euo pipefail
cd "$(dirname "$0")"
source delat/hitta-quarto.sh
echo "Bygger med Quarto $v"

rm -rf _site || { echo "Kunde inte tömma _site. Stäng en pågående quarto preview och försök igen." >&2; exit 1; }
"$hittad" render sv
"$hittad" render en
mkdir -p _site/fonts && cp delat/typsnitt.css _site/ && cp delat/fonts/*.woff2 delat/fonts/OFL-*.txt _site/fonts/
cp -r bilder _site/
# Bara pdf:er som någon publikation eller något projekt länkar till publiceras.
mkdir -p _site/pdf
grep -ohE '"pdf/[^"]+\.pdf"' delat/publikationer.yml delat/projekt.yml | tr -d '"' | sort -u | while read -r f; do
  cp "$f" _site/pdf/ || { echo "Hittar inte $f, som anges i publikationer.yml eller projekt.yml." >&2; exit 1; }
done
"$hittad" pandoc lua delat/exportera.lua --bib _site/publikationer.bib
"$hittad" pandoc lua delat/exportera.lua --sprak en --bib _site/en/publications.bib
# Sökmotorerna behöver hitta båda språkens sidlistor. 404-sidan ska inte vara med.
for f in _site/sitemap.xml _site/en/sitemap.xml; do
  sed 's#/index\.html</loc>#/</loc>#' "$f" > "$f.ny" && mv "$f.ny" "$f"
done
sed 's#/sitemap\.xml#/en/sitemap.xml#' _site/robots.txt > _site/robots.ny
cat _site/robots.ny >> _site/robots.txt && rm -f _site/robots.ny _site/en/robots.txt
echo "Klart. Sidan ligger i _site/"
