#!/bin/bash

# gpush.sh - git push helper for protected main branch with PR flow
# Usage: ./gpush.sh <file-or-pattern> "commit message"

if [ $# -ne 2 ]; then
  echo "Usage: $0 <file-or-pattern> \"commit message\""
  exit 1
fi

file_or_pattern=$1
commit_message=$2

# Get current branch
current_branch=$(git rev-parse --abbrev-ref HEAD)

# Generate new branch name: currentbranch-timestamp
timestamp=$(date +%Y%m%d%H%M%S)
new_branch="${current_branch}-pr-${timestamp}"

# Create and checkout new branch
git checkout -b "$new_branch"

# Stage files
git add "$file_or_pattern"

# Commit changes
if ! git commit -m "$commit_message"; then
  echo "No changes committed. Checking for unpushed commits..."
  if git log origin/"$new_branch"..HEAD | grep . >/dev/null; then
    echo "Found unpushed commits. Attempting to push..."
  else
    echo "Nothing to commit or push."
    exit 1
  fi
fi

# Push new branch
git push -u origin "$new_branch"

# Print GitHub PR creation URL
repo_url=$(git config --get remote.origin.url)
# Convert SSH URL to HTTPS URL if needed
if [[ $repo_url == git@github.com:* ]]; then
  repo_url=${repo_url/git@github.com:/https://github.com/}
fi
repo_url=${repo_url%.git}

echo ""
echo "Create a Pull Request here:"
echo "$repo_url/compare/$current_branch...$new_branch?expand=1"






















exit 0;


#!/bin/bash

# gpush.sh - Simple git push helper script
# Usage: ./gpush.sh <file-or-pattern> "commit message"
# Only one file or pattern allowed, or "." for all files

# Check we have exactly two arguments
if [ $# -ne 2 ]; then
  echo "Usage: $0 <file-or-pattern> \"commit message\""
  exit 1
fi

file_or_pattern=$1
commit_message=$2

# Stage only the specified file(s)/pattern
git add "$file_or_pattern"

# Commit with the provided message
if ! git commit -m "$commit_message"; then
  echo "No changes committed. Checking for unpushed commits..."
  if git log origin/$(git rev-parse --abbrev-ref HEAD)..HEAD | grep . >/dev/null; then
    echo "Found unpushed commits. Attempting to push..."
  else
    echo "Nothing to commit or push."
    exit 1
  fi
fi

# Get current branch name
current_branch=$(git rev-parse --abbrev-ref HEAD)

# Push to the current branch on origin
git push origin "$current_branch"

