#!/usr/bin/env bash
set -Eeuo pipefail

OWNER=""
INSTALL_BIN_DIR="$HOME/.local/bin"
CONFIG_DIR="$HOME/.config/repo-new"
SKILL_SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/skill/fast-github-repo"
SKILL_DEST_DIR="$HOME/.agents/skills/fast-github-repo"
UPDATE_SHELL_RC=1

usage() {
  cat <<'USAGE'
Usage:
  ./install.sh [--owner <github-owner>] [--no-shell-rc]

Options:
  --owner <github-owner>  Default GitHub owner for created repos. Required.
  --no-shell-rc           Do not update ~/.bashrc or ~/.zshrc with ~/.local/bin

Installs:
  ~/.local/bin/repo-new
  ~/.config/repo-new/config.env
  ~/.agents/skills/fast-github-repo/SKILL.md
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --owner)
      [[ $# -ge 2 ]] || { echo "--owner requires a value" >&2; exit 2; }
      OWNER="$2"
      shift 2
      ;;
    --no-shell-rc)
      UPDATE_SHELL_RC=0
      shift
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage
      exit 2
      ;;
  esac
done

if [[ -z "$OWNER" ]]; then
  cat >&2 <<'ERROR'
install.sh: missing required --owner <github-owner>

Specify your own GitHub username explicitly, for example:
  ./install.sh --owner your-github-username
ERROR
  exit 2
fi

mkdir -p "$INSTALL_BIN_DIR" "$CONFIG_DIR" "$SKILL_DEST_DIR"

cp "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/bin/repo-new" "$INSTALL_BIN_DIR/repo-new"
chmod +x "$INSTALL_BIN_DIR/repo-new"

cat > "$CONFIG_DIR/config.env" <<CONFIG_EOF
# repo-new configuration
REPO_NEW_OWNER="${OWNER}"
REPO_NEW_VISIBILITY="--public"
REPO_NEW_REMOTE="origin"
REPO_NEW_BRANCH="main"
REPO_NEW_COMMIT_MESSAGE="Initial commit"
CONFIG_EOF

rm -rf "$SKILL_DEST_DIR"
mkdir -p "$(dirname "$SKILL_DEST_DIR")"
cp -R "$SKILL_SRC_DIR" "$SKILL_DEST_DIR"

if [[ "$UPDATE_SHELL_RC" -eq 1 ]]; then
  rc_file=""
  shell_name="$(basename "${SHELL:-}")"
  if [[ "$shell_name" == "zsh" ]]; then
    rc_file="$HOME/.zshrc"
  elif [[ "$shell_name" == "bash" ]]; then
    rc_file="$HOME/.bashrc"
  elif [[ -f "$HOME/.zshrc" ]]; then
    rc_file="$HOME/.zshrc"
  else
    rc_file="$HOME/.bashrc"
  fi

  touch "$rc_file"
  if ! grep -Fq 'export PATH="$HOME/.local/bin:$PATH"' "$rc_file"; then
    {
      echo ''
      echo '# repo-new'
      echo 'export PATH="$HOME/.local/bin:$PATH"'
    } >> "$rc_file"
  fi
fi

cat <<DONE
Installed repo-new.

Binary:
  $INSTALL_BIN_DIR/repo-new

Config:
  $CONFIG_DIR/config.env

Codex skill:
  $SKILL_DEST_DIR/SKILL.md

Next steps:
  1. Open a new shell, or run: export PATH="\$HOME/.local/bin:\$PATH"
  2. Authenticate GitHub CLI if needed: gh auth login
  3. Test from an empty folder: repo-new test-fast-repo

DONE
