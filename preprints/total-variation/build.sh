#!/bin/sh
set -eu
cd "$(dirname "$0")"
export SOURCE_DATE_EPOCH=1797465600 FORCE_SOURCE_DATE=1
out=$(mktemp -d)
trap 'rm -f "$out"/*.log "$out"/*.aux "$out"/*.pdf && rmdir "$out"' EXIT
for n in paper paper.fr; do
  pdflatex -no-shell-escape -halt-on-error -interaction=nonstopmode -output-directory="$out" "$n.tex"
  cp "$out/$n.pdf" .
done
sha256sum paper*.pdf paper*.tex > SHA256SUMS.txt
