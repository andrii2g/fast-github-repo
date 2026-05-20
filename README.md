# fast-github-repo

Fast, deterministic GitHub repository creation for daily project work.

This tool installs a local command named `repo-new` and an optional Codex skill named `fast-github-repo`.

The target workflow is:

```bash
repo-new some-name --owner your-github-username
```

From the current folder, this command creates a default `README.md` if needed, initializes Git, creates the initial commit, creates a GitHub repository under the owner you specify, adds `origin`, and pushes immediately over SSH.

## Why?

I'm lazy! (I'm not, but...) Creating a repository is routine work. I want to make it working by a very simple command.

The intended AI-agent workflow is:

1. Create the GitHub repository immediately.
2. Push the current folder as the initial commit.

## Quickstart

### 1. Install dependencies

```bash
sudo apt update
sudo apt install -y git gh
```

Verify:

```bash
git --version
gh --version
```

### 2. Authenticate GitHub CLI

```bash
gh auth login
```

Choose GitHub.com and authenticate once. This tool expects Git pushes to GitHub to work over SSH.

### 3. Clone this repository

```bash
git clone git@github.com:andrii2g/fast-github-repo.git
cd fast-github-repo
```

If you are installing from a downloaded archive, enter the extracted folder instead.

### 4. Install the command and Codex skill

```bash
./install.sh --owner your-github-username
```

`--owner` is your GitHub username.

The installer places files here:

```text
~/.local/bin/repo-new
~/.config/repo-new/config.env
~/.agents/skills/fast-github-repo/SKILL.md
```

Open a new shell, or run:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

### 5. Create a repository from the current folder

```bash
mkdir my-new-project
cd my-new-project
repo-new my-new-project --owner your-github-username
```

Expected result:

```text
https://github.com/your-username/my-new-project
```

## Command usage

```bash
repo-new <repo-name> --owner <owner> [--public|--private] [--description <text>]
repo-new <owner>/<repo-name> [--public|--private] [--description <text>]
```

Examples:

```bash
repo-new repo-name --owner your-github-username
repo-new repo-name --private --owner your-github-username
repo-new your-username/repo-name --public
repo-new repo-name --owner your-github-username --description "Small utility for daily automation"
```

## Configuration

Default configuration is stored in:

```text
~/.config/repo-new/config.env
```

Example:

```bash
REPO_NEW_VISIBILITY="--public"
REPO_NEW_REMOTE="origin"
REPO_NEW_BRANCH="main"
REPO_NEW_COMMIT_MESSAGE="Initial commit"
```

Environment variables override defaults at runtime:

```bash
REPO_NEW_VISIBILITY=--private repo-new your-repo-name
```

## Codex skill setup

The installer copies the skill into:

```text
~/.agents/skills/fast-github-repo
```

Codex prompt example:

```text
Use fast-github-repo. Create a public GitHub repository your-github-username/your-repo-name using the current folder as root. After repository creation, continue with the requested task.
```

Short version:

```text
Create repo your-github-username/repo-name first, then continue.
```

The skill instructs Codex to run:

```bash
repo-new your-github-username/your-repo-name
```

## Creating this repository on GitHub

If this is the first time publishing the tool itself, from the repository root run:

```bash
./scripts/bootstrap-this-repo.sh your-github-username fast-github-repo --public
```

This is intended as the final manual repository creation step. After that, use `repo-new` for future projects.

## Uninstall

```bash
./uninstall.sh
```

This removes the command and Codex skill. It keeps the config file unless you remove it manually.
