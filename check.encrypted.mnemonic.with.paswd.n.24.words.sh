#!/bin/bash
# check.encrypted.mnemonic.with.paswd.n.24.words.sh
# Wrapper to run the Node.js helper with args or prompt input if missing

HELPER="bin/helpers/check-encrypted-mnemonic-with-paswd-n-24-words.js"

if [ $# -eq 3 ]; then
  ENC_STR="$1"
  PASSWORD="$2"
  MNEMONIC="$3"
else
  read -p "Enter encrypted mnemonic string: " ENC_STR
  read -sp "Enter password: " PASSWORD
  echo
  read -p "Enter 24 verified mnemonic words (quoted): " MNEMONIC
fi

node "$HELPER" "$ENC_STR" "$PASSWORD" "$MNEMONIC"

