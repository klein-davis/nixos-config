#!/usr/bin/bash
# Use instead of `nix flake update`: only runs on a clean tree, so the new
# flake.lock gets its own commit (commit.sh enforces that).
# Usage: flake-update.sh [input...]
cd "$(git rev-parse --show-toplevel)" || exit 1
if [[ -n "$(git status --porcelain)" ]]; then
  echo "Refusing to update: uncommitted changes. Commit them first (commit.sh)." >&2
  git status --short >&2
  exit 1
fi
exec nix flake update "$@"
