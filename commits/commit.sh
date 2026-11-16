#!/usr/bin/bash

# Usage: commit.sh [--allow-mixed]
# Refuses to commit flake.lock together with files other than flake.nix,
# so input bumps and config edits land in separate commits.
allow_mixed=0
[[ "$1" == "--allow-mixed" ]] && allow_mixed=1

# Check for uncommitted changes (both staged and unstaged)
git diff --quiet --exit-code HEAD > /dev/null 2>&1

# Exit if there are no changes
if [ $? -eq 0 ]; then
  echo "No changes detected. Skipping commit."
  exit 0
fi

# Everything `git add -A` below would commit: tracked changes + untracked files
all_changed=$( { git diff --name-only HEAD; git ls-files --others --exclude-standard; } | sort -u )
if grep -qx 'flake.lock' <<<"$all_changed" && (( ! allow_mixed )); then
  others=$(grep -vx -e 'flake.lock' -e 'flake.nix' <<<"$all_changed")
  if [[ -n "$others" ]]; then
    echo "Refusing to commit: flake.lock changed together with other files:" >&2
    echo "$others" >&2
    echo "Commit flake.lock (and flake.nix) separately, or rerun with --allow-mixed." >&2
    exit 1
  fi
fi

# Get a list of changed files
changed_files=$(git diff --cached --name-only)

# Print a condensed list of changes (if any)
if [[ ! -z "$changed_files" ]]; then
  echo "Changes detected:"
  echo "$changed_files"
fi

# Stage all unstaged changes
git add -A

# Check for uncommitted changes
git diff --cached --name-only > /dev/null 2>&1
# Commit with timestamp message
git commit -m "$(date +'%Y-%m-%d %H:%M:%S')"

echo "Committed changes with timestamp!"
