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
  # Meld with working copy (left) vs HEAD (right)
  meld "$arg1" <(git show HEAD:"$arg1")
elif [ "$#" -eq 2 ]; then
  arg1="$1"
  arg2="$2"
  # Arg1 must contain HEAD, Arg2 must be tracked file/path
  if [[ "$arg1" != *HEAD* ]]; then
    usage
  fi
  check_tracked "$arg2"
  meld <(git show "$arg1":"$arg2") "$arg2"
elif [ "$#" -eq 3 ]; then
  arg1="$1"
  arg2="$2"
  arg3="$3"
  # Arg1 and Arg2 must contain HEAD, Arg3 must be tracked file/path
  if [[ "$arg1" != *HEAD* ]] || [[ "$arg2" != *HEAD* ]]; then
    usage
  fi
  check_tracked "$arg3"
  meld <(git show "$arg1":"$arg3") <(git show "$arg2":"$arg3")
else
  usage
fi

