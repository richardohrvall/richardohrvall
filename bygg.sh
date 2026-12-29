#!/usr/bin/env bash
# Bygger hela sidan till _site/. Hämtar Quarto om det saknas på Linux.
set -euo pipefail
cd "$(dirname "$0")"
V=1.10.18
if ! command -v quarto >/dev/null; then
  mkdir -p .quarto-bin
  curl -fsSL "https://github.com/quarto-dev/quarto-cli/releases/download/v$V/quarto-$V-linux-amd64.tar.gz" | tar xz -C .quarto-bin
  export PATH="$PWD/.quarto-bin/quarto-$V/bin:$PATH"
fi
rm -rf _site
quarto render sv
quarto render en
mkdir -p _site/fonts && cp delat/typsnitt.css _site/ && cp delat/fonts/*.woff2 delat/fonts/OFL-*.txt _site/fonts/
cp -r pdf bilder _site/
