#!/bin/bash

usage() {
  echo "Usage:"
  echo "  $0 <file-or-path>                   # Compare working copy to latest commit (HEAD)"
  echo "  $0 HEAD <file-or-path>              # Compare latest commit (HEAD) to working copy"
  echo "  $0 HEAD HEAD~1 <file-or-path>      # Compare two commits"
  exit 1
}

# Check if given path/file is tracked by git
check_tracked() {
  local path="$1"
  if ! git ls-files --error-unmatch "$path" &>/dev/null; then
    echo "Error: '$path' is not tracked by git in this repository."
    exit 1
  fi
}

# Args count check
if [ "$#" -eq 1 ]; then
  arg1="$1"
  # Arg1 must NOT contain HEAD and must be a tracked file/path
  if [[ "$arg1" == *HEAD* ]]; then
    usage
  fi
  check_tracked "$arg1"
  tmpfile=$(mktemp)
  git show HEAD:"$arg1" > "$tmpfile"
  meld "$arg1" "$tmpfile"
  rm -f "$tmpfile"
elif [ "$#" -eq 2 ]; then
  arg1="$1"
  arg2="$2"
  # Arg1 must contain HEAD, Arg2 must be tracked file/path
  if [[ "$arg1" != *HEAD* ]]; then
    usage
  fi
  check_tracked "$arg2"
  tmpfile=$(mktemp)
  git show "$arg1":"$arg2" > "$tmpfile"
  meld "$tmpfile" "$arg2"
  rm -f "$tmpfile"
elif [ "$#" -eq 3 ]; then
  arg1="$1"
  arg2="$2"
  arg3="$3"
  # Arg1 and Arg2 must contain HEAD, Arg3 must be tracked file/path
  if [[ "$arg1" != *HEAD* ]] || [[ "$arg2" != *HEAD* ]]; then
    usage
  fi
  check_tracked "$arg3"
  tmpfile1=$(mktemp)
  tmpfile2=$(mktemp)
  git show "$arg1":"$arg3" > "$tmpfile1"
  git show "$arg2":"$arg3" > "$tmpfile2"
  meld "$tmpfile1" "$tmpfile2"
  rm -f "$tmpfile1" "$tmpfile2"
else
  usage
fi

