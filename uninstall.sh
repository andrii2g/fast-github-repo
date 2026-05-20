#!/usr/bin/env bash
set -Eeuo pipefail

rm -f "$HOME/.local/bin/repo-new"
rm -rf "$HOME/.agents/skills/fast-github-repo"

cat <<DONE
Removed:
  ~/.local/bin/repo-new
  ~/.agents/skills/fast-github-repo

Kept configuration file, if present:
  ~/.config/repo-new/config.env

Remove it manually if you no longer need it:
  rm -f ~/.config/repo-new/config.env
DONE
