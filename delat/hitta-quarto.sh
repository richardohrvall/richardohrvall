# Hittar en Quarto som är ny nog och lägger sökvägen i $hittad. Används av bygg.sh och exportera.sh.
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
