#!/usr/bin/env bash
# Publikationslistan som Word, Excel (CSV) och BibTeX, i mappen export/. Exempel:
#   bash exportera.sh                                  alla publikationer
#   bash exportera.sh --typ artikel,bok --fran 2020    ett urval, till exempel för en ansökan
#   bash exportera.sh --utvalda --sprak en             de utvalda, på engelska
set -euo pipefail
cd "$(dirname "$0")"
source delat/hitta-quarto.sh
mkdir -p export
"$hittad" pandoc lua delat/exportera.lua --ut export "$@"
