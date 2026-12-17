#!/bin/sh
set -eu
cd "$(dirname "$0")"
out=$(mktemp -d)
trap 'rm -f "$out"/*.log "$out"/*.aux "$out"/*.out "$out"/*.pdf && rmdir "$out"' EXIT
export SOURCE_DATE_EPOCH=1797465600
export FORCE_SOURCE_DATE=1
for name in paper paper.fr; do
  for pass in 1 2; do
    (cd latex && pdflatex -interaction=nonstopmode -halt-on-error -output-directory="$out" "$name.tex")
  done
  cp "$out/$name.pdf" .
done
