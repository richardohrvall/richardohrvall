#!/usr/bin/env bash
# Bygger hela sidan till _site/. Fungerar i Git Bash på Windows, på Mac och på Linux.
set -euo pipefail
cd "$(dirname "$0")"
KRAV=1.10

# Använd den första Quarto som är ny nog. RStudio kan ha en egen, äldre version.
hittad=""
kandidater=(quarto)
if command -v cygpath >/dev/null; then
  kandidater+=("$(cygpath -u "${LOCALAPPDATA:-C:/}")/Programs/Quarto/bin/quarto.exe"
               "$(cygpath -u "${PROGRAMFILES:-C:/Program Files}")/Quarto/bin/quarto.exe")
fi
for q in "${kandidater[@]}"; do
  command -v "$q" >/dev/null || continue
  v="$("$q" --version | tr -d '\r')"
  if [ "$(printf '%s\n' "$KRAV" "$v" | sort -V | head -n 1)" = "$KRAV" ]; then hittad="$q"; break; fi
  echo "Hoppar över Quarto $v ($q), som är för gammal."
done
if [ -z "$hittad" ]; then
  echo "Quarto $KRAV eller senare behövs. Hämta på https://quarto.org/docs/get-started/ och öppna terminalen på nytt." >&2
  exit 1
fi
echo "Bygger med Quarto $v"

rm -rf _site || { echo "Kunde inte tömma _site. Stäng en pågående quarto preview och försök igen." >&2; exit 1; }
"$hittad" render sv
"$hittad" render en
mkdir -p _site/fonts && cp delat/typsnitt.css _site/ && cp delat/fonts/*.woff2 delat/fonts/OFL-*.txt _site/fonts/
cp -r pdf bilder _site/
echo "Klart. Sidan ligger i _site/"
