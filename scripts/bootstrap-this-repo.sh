#!/usr/bin/env bash
set -Eeuo pipefail

OWNER="${1:-}"
REPO_NAME="${2:-fast-github-repo}"
VISIBILITY="${3:---public}"

if [[ -z "$OWNER" ]]; then
  cat >&2 <<'ERROR'
bootstrap-this-repo.sh: missing required owner argument

Usage:
  ./scripts/bootstrap-this-repo.sh <owner> [repo-name] [--public|--private]
ERROR
  exit 2
fi

case "$VISIBILITY" in
  --public|--private) ;;
  *) echo "Visibility must be --public or --private" >&2; exit 2 ;;
esac

command -v git >/dev/null 2>&1 || { echo "git is required" >&2; exit 1; }
command -v gh >/dev/null 2>&1 || { echo "gh is required" >&2; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "Run gh auth login first" >&2; exit 1; }

if [[ ! -e .git ]]; then
  git init -b main >/dev/null 2>&1 || {
    git init >/dev/null
    git symbolic-ref HEAD refs/heads/main
  }
fi

if ! git config user.name >/dev/null 2>&1; then
  git config user.name "$OWNER"
fi

if ! git config user.email >/dev/null 2>&1; then
  git config user.email "${OWNER}@users.noreply.github.com"
fi

git add .
if ! git diff --cached --quiet; then
  git commit -m "Initial commit"
fi

GH_PROMPT_DISABLED=1 gh repo create "${OWNER}/${REPO_NAME}" "$VISIBILITY"

git remote add origin "git@github.com:${OWNER}/${REPO_NAME}.git"
current_branch="$(git symbolic-ref --quiet --short HEAD 2>/dev/null || true)"
if [[ -z "$current_branch" ]]; then
  current_branch="main"
fi

git push -u origin "$current_branch"

echo "Created: https://github.com/${OWNER}/${REPO_NAME}"
