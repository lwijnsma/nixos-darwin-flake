#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

HOST=MacBook-Pro-van-Laurens

nix flake update "$@"
nix build ".#darwinConfigurations.$HOST.system" -o result
nvd diff /run/current-system ./result

read -rp "Switch? [y/N] " answer
if [[ $answer != y ]]; then
  git checkout -- flake.lock
  rm -f result
  exit 0
fi

sudo darwin-rebuild switch --flake ".#$HOST"
rm -f result

if git diff --quiet -- . ':!flake.lock'; then
  git add flake.lock
  git commit -m "Update flake.lock"
else
  echo "Other uncommitted changes present; flake.lock not committed."
fi
