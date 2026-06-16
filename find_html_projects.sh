#!/bin/bash

# Find all directories up to 2 levels deep
find . -maxdepth 2 -type d -not -path '.' | while read -r dir; do
  # Count files in this directory
  files=( "$dir"/* )

  # Check if exactly one file and it's an HTML file
  if [[ ${#files[@]} -eq 1 && "${files[0]##*/}" == *.html ]]; then
    # Print the directory and the HTML file
    echo "Single-file project: $dir"
    echo "  File: ${files[0]##*/}"
    echo ""
  fi
done
