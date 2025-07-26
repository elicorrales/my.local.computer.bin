#!/bin/bash

# gpush.sh - git push helper for protected main branch with PR flow
# Usage: ./gpush.sh <file-or-pattern> "commit message"
#    or ./gpush.sh          (when on PR branch, to check merge & cleanup)

if [ $# -eq 0 ]; then
  # No params: assume on PR branch, check if merged, then cleanup

  # Abort if untracked files are present
  if git ls-files --others --exclude-standard | grep . >/dev/null; then
    echo "⚠️  ERROR: Untracked files detected. Please stage or discard them first."
    echo
    git ls-files --others --exclude-standard
    echo
    exit 1
  fi

  current_branch=$(git rev-parse --abbrev-ref HEAD)

  if [[ "$current_branch" != "main" ]]; then
    git fetch origin main

    if git merge-base --is-ancestor "$current_branch" origin/main; then
      echo "PR branch merged upstream. Cleaning up..."

      # Checkout main and pull latest
      git checkout main
      git pull origin main

      # Delete local PR branch
      git branch -d "$current_branch"

      # Check if remote branch exists before deleting remote branch
      if git ls-remote --exit-code --heads origin "$current_branch" > /dev/null; then
        git push origin --delete "$current_branch"
      else
        echo "Remote branch '$current_branch' does not exist. Skipping remote delete."
      fi

      echo "Cleanup done. On main branch."
      exit 0
    else
      echo "PR branch not merged yet. Checking for missed push..."
      if ! git ls-remote --exit-code --heads origin "$current_branch" > /dev/null; then
        echo "Remote branch missing. Attempting push now..."
        git push -u origin "$current_branch"
        echo "Push re-attempted. Re-run script after PR merge."
      else
        echo "Remote branch exists. No cleanup done."
      fi
      exit 0
    fi
  else
    # On main branch with no args - check for changes and prompt commit message

#OLD
#####################################
    # Get all changed files (staged or unstaged)
#    changed_files=$(git status --porcelain | grep -E '^[ MARCD]' | cut -c4-)
#####################################

#NEW
#####################################
    # Get all changed files (staged or unstaged), excluding rename lines
    changed_files=$( (git diff --name-only --cached; git ls-files --modified) | sort -u )
#####################################



    if [ -z "$changed_files" ]; then
      echo "No changes detected. Nothing to commit."
      exit 0
    fi

    echo "Detected changes in these files:"
    echo ""
    while IFS= read -r file; do
      echo "  - $file"
    done <<< "$changed_files"
    echo ""

    # Prompt for commit message
    read -rp "Enter commit message: " commit_message

    if [ -z "$commit_message" ]; then
      echo "Commit message empty. Aborting."
      exit 1
    fi

    # Stage files and commit on new branch
    current_branch=$(git rev-parse --abbrev-ref HEAD)
    timestamp=$(date +%Y%m%d%H%M%S)
    new_branch="${current_branch}-pr-${timestamp}"

    git checkout -b "$new_branch"

    while IFS= read -r file; do
      git add "$file"
    done <<< "$changed_files"

    if ! git commit -m "$commit_message"; then
      echo "Failed to commit changes."
      exit 1
    fi

    git push -u origin "$new_branch"

    # Generate PR URL
    repo_url=$(git config --get remote.origin.url)
    if [[ $repo_url == git@github.com:* ]]; then
      repo_url=${repo_url/git@github.com:/https://github.com/}
    fi
    repo_url=${repo_url%.git}

    echo ""
    echo "==============================================="
    echo "!!! ATTENTION: CREATE A PULL REQUEST NOW !!!"
    echo "==============================================="
    echo ""
    echo "👉 PR URL:"
    echo "$repo_url/compare/$current_branch...$new_branch?expand=1"
    echo ""

    exit 0
  fi

elif [ $# -eq 2 ]; then
  file_or_pattern=$1
  commit_message=$2

  # Abort if untracked files are present
  if git ls-files --others --exclude-standard | grep . >/dev/null; then
    echo "⚠️  ERROR: Untracked files detected. Please stage or discard them first."
    echo
    git ls-files --others --exclude-standard
    echo
    exit 1
  fi

  current_branch=$(git rev-parse --abbrev-ref HEAD)

  # Check for uncommitted changes in the specified files/pattern
  if git diff --quiet -- "$file_or_pattern" && git diff --cached --quiet -- "$file_or_pattern"; then
    # No unstaged or staged changes
    # Check for unpushed commits
    if git log origin/"$current_branch"..HEAD | grep . >/dev/null; then
      echo "No changes to commit, but found unpushed commits. Pushing current branch..."
      git push origin "$current_branch"
      exit 0
    else
      echo "No changes to commit or unpushed commits. Nothing to do."
      exit 1
    fi
  fi

  # Changes exist - create new branch off current branch
  timestamp=$(date +%Y%m%d%H%M%S)
  new_branch="${current_branch}-pr-${timestamp}"

  git checkout -b "$new_branch"

  git add "$file_or_pattern"

  if ! git commit -m "$commit_message"; then
    echo "Failed to commit changes."
    exit 1
  fi

  git push -u origin "$new_branch"

  # Generate PR URL
  repo_url=$(git config --get remote.origin.url)
  if [[ $repo_url == git@github.com:* ]]; then
    repo_url=${repo_url/git@github.com:/https://github.com/}
  fi
  repo_url=${repo_url%.git}

  echo ""
  echo "==============================================="
  echo "!!! ATTENTION: CREATE A PULL REQUEST NOW !!!"
  echo "==============================================="
  echo ""
  echo "👉 PR URL:"
  echo "$repo_url/compare/$current_branch...$new_branch?expand=1"
  echo ""

else
  echo "Usage: $0 <file-or-pattern> \"commit message\"  OR  $0"
  exit 1
fi

exit 0;

