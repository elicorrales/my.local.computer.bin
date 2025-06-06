#!/bin/bash

# bin/check-randomness.sh
# Wrapper for bin/helpers/check-randomness.js

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
JS_SCRIPT="$SCRIPT_DIR/helpers/check-randomness.js"

if [ -z "$1" ]; then
  echo "Enter/paste your 24 BIP39 words, then press [ENTER]:"
  read -r mnemonic
else
  mnemonic="$*"
fi

mnemonic=$(echo "$mnemonic" | xargs)
word_count=$(echo "$mnemonic" | wc -w)

if [ "$word_count" -ne 24 ]; then
  echo "Error: Expected 24 words, got $word_count."
  exit 1
fi

node "$JS_SCRIPT" "$mnemonic"

