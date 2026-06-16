#!/usr/bin/env bash
find . \
  \( -path '*/.git' -o -path '*/.git/*' \) -prune -o \
  -type f -print0 |
while IFS= read -r -d '' f; do
  printf "%10d  %s\n" "$(wc -l < "$f")" "$f"
done |
sort -nr
