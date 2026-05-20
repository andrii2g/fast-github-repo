# PLAN.md — fast-github-repo

## Project goal

Create a small Linux-first utility that makes GitHub repository creation fast, deterministic, and easy for both humans and AI coding agents.

The core command must be:

```bash
repo-new <repo-name>
```

From the current folder, the command must:

1. Create a default `README.md` if one does not already exist.
2. Initialize Git in the current folder if needed.
3. Stage files.
4. Create an initial commit.
5. Create a GitHub repository under the configured GitHub owner.
6. Add `origin` as the remote.
7. Push the initial commit.
8. Print the GitHub repository URL.

The default owner is `andrii2g`. The default visibility is public.

## Main use case

The user often asks Codex to build new projects. Repository creation keeps appearing inside `PLAN.md` and slows the workflow down.

This tool changes the workflow to:

1. User opens the intended project folder.
2. User asks Codex: `Create repo some-name first, then analyze PLAN.md.`
3. Codex invokes the `fast-github-repo` skill.
4. Codex runs `repo-new some-name` immediately.
5. Only after repository creation succeeds, Codex reads and analyzes `PLAN.md`.

## Non-goals

Do not add these by default:

- License generation.
- `.gitignore` generation for newly created user projects.
- Starter source code.
- GitHub Actions.
- GitHub Issues setup.
- GitHub labels.
- GitHub project boards.
- Releases.
- Branch protection.
- Repository templates.

The tool should create only the minimum required repository baseline unless the user explicitly requests more.

## Repository name

Use:

```text
fast-github-repo
```

Expected GitHub repository:

```text
https://github.com/andrii2g/fast-github-repo
```

## Expected repository structure

```text
fast-github-repo/
├── README.md
├── PLAN.md
├── .gitignore
├── install.sh
├── uninstall.sh
├── bin/
│   └── repo-new
├── docs/
│   ├── CODEX_SKILL_SETUP.md
│   └── EXAMPLES.md
├── scripts/
│   └── bootstrap-this-repo.sh
└── skill/
    └── fast-github-repo/
        ├── SKILL.md
        └── agents/
            └── openai.yaml
```

## Implementation details

### 1. `bin/repo-new`

Implement a Bash CLI with strict mode:

```bash
set -Eeuo pipefail
```

Supported usage:

```bash
repo-new <repo-name>
repo-new <repo-name> --private
repo-new <repo-name> --public
repo-new <repo-name> --owner <owner>
repo-new <owner>/<repo-name>
repo-new <repo-name> --description "Repository description"
```

Default values:

```text
REPO_NEW_OWNER=andrii2g
REPO_NEW_VISIBILITY=--public
REPO_NEW_REMOTE=origin
REPO_NEW_BRANCH=main
REPO_NEW_COMMIT_MESSAGE=Initial commit
```

Read configuration from:

```text
~/.config/repo-new/config.env
```

Environment variables should override built-in defaults.

#### Required checks

The command must verify:

1. `git` exists.
2. `gh` exists.
3. `gh auth status` succeeds.
4. Repository name is not empty.
5. Repository name contains only letters, numbers, dots, underscores, and hyphens.
6. Visibility is either `--public` or `--private`.
7. Current folder is not accidentally inside another parent Git repository unless it has its own `.git` directory.
8. The target remote name, normally `origin`, does not already exist.

#### README behavior

If `README.md` does not exist, create:

```markdown
# <repo-name>

Created by [<owner>](https://github.com/<owner>).

## Overview

TODO: Describe what this project does.

## Usage

TODO: Add usage instructions.

## Notes

TODO: Add implementation notes, limitations, or roadmap.
```

If `README.md` already exists, do not overwrite it.

#### Git behavior

If `.git` does not exist in the current folder:

```bash
git init -b main
```

If `git init -b main` fails on older Git versions, fall back to:

```bash
git init
git symbolic-ref HEAD refs/heads/main
```

Stage files:

```bash
git add .
```

If staged changes exist, commit:

```bash
git commit -m "Initial commit"
```

If staged changes do not exist, continue with existing commits.

If local Git identity is missing, set a local-only fallback:

```bash
git config user.name "<owner>"
git config user.email "<owner>@users.noreply.github.com"
```

#### GitHub CLI behavior

Use `gh repo create` non-interactively:

```bash
GH_PROMPT_DISABLED=1 gh repo create "<owner>/<repo-name>" --public
```

For private repositories:

```bash
GH_PROMPT_DISABLED=1 gh repo create "<owner>/<repo-name>" --private
```

If a description was passed, add:

```bash
--description "<description>"
```

Then set the remote explicitly to SSH and push:

```bash
git remote add origin "git@github.com:<owner>/<repo-name>.git"
git push -u origin main
```

#### Output

On success, print:

```text
Created and pushed:
https://github.com/<owner>/<repo-name>
```

On failure, print a clear error message to stderr and exit non-zero.

### 2. `install.sh`

Implement an installer that:

1. Requires `--owner <github-owner>` and exits with a clear error if it is omitted.
2. Copies `bin/repo-new` to:

   ```text
   ~/.local/bin/repo-new
   ```

3. Creates:

   ```text
   ~/.config/repo-new/config.env
   ```

4. Writes owner and default settings into config.
5. Copies the Codex skill into:

   ```text
   ~/.agents/skills/fast-github-repo
   ```

6. Ensures `~/.local/bin` is in PATH by updating the active shell rc file unless `--no-shell-rc` is passed.
7. Prints exact next steps after installation.

### 3. `uninstall.sh`

Implement an uninstaller that removes:

```text
~/.local/bin/repo-new
~/.agents/skills/fast-github-repo
```

Do not automatically delete:

```text
~/.config/repo-new/config.env
```

Instead, print the manual command for deleting it.

### 4. Codex skill

Create:

```text
skill/fast-github-repo/SKILL.md
```

The skill must instruct Codex to:

1. Use the skill when the user asks to create, initialize, publish, push, or set up a GitHub repository.
2. Create the repository before reading `PLAN.md`.
3. Default to public visibility.
4. Use private only when explicitly requested.
5. Extract the repository name from the prompt.
6. If no name is provided, derive it from the current folder name.
7. Run:

   ```bash
   repo-new <repo-name>
   ```

8. Report the repository URL.
9. Continue to `PLAN.md` analysis only after successful repository creation.
10. Avoid creating extra files unless explicitly requested.

Create optional Codex UI metadata:

```text
skill/fast-github-repo/agents/openai.yaml
```

Use:

```yaml
interface:
  display_name: "Fast GitHub Repo"
  short_description: "Create GitHub repositories from the current folder before project analysis."
  default_prompt: "Create a GitHub repository from the current folder first, then continue with the requested task."
policy:
  allow_implicit_invocation: true
```

### 5. README quickstart

The README must include:

1. Short explanation of the problem.
2. Linux dependency installation commands for Ubuntu/Debian, Fedora, and Arch.
3. `gh auth login` step.
4. Installation command:

   ```bash
   ./install.sh --owner your-github-username
   ```

5. Test command:

   ```bash
   mkdir my-new-tool
   cd my-new-tool
   repo-new my-new-tool
   ```

6. Codex prompt examples.
7. Instructions for creating the repository that contains this tool.
8. Uninstall instructions.

### 6. `scripts/bootstrap-this-repo.sh`

Create a helper script for publishing this repository itself.

Usage:

```bash
./scripts/bootstrap-this-repo.sh andrii2g fast-github-repo --public
```

It should:

1. Initialize Git if needed.
2. Create an initial commit if needed.
3. Run:

   ```bash
   gh repo create andrii2g/fast-github-repo --public
   ```

4. Add `origin` as `git@github.com:andrii2g/fast-github-repo.git` and push.
5. Print the created URL.

## Test plan

### Local syntax checks

Run:

```bash
bash -n bin/repo-new
bash -n install.sh
bash -n uninstall.sh
bash -n scripts/bootstrap-this-repo.sh
```

### Local install test

Run from the repository root:

```bash
./install.sh --owner your-github-username
command -v repo-new
repo-new --help
```

Expected:

- `repo-new` is installed in `~/.local/bin`.
- `repo-new --help` prints usage.
- Skill exists at `~/.agents/skills/fast-github-repo/SKILL.md`.

### Dry manual test with a real repository

From a temporary folder:

```bash
mkdir /tmp/repo-new-test-project
cd /tmp/repo-new-test-project
repo-new repo-new-test-project
```

Expected:

1. `README.md` exists.
2. `.git` exists.
3. GitHub repository exists.
4. `origin` points to the new repository.
5. `git status` is clean.
6. GitHub repository contains the initial README commit.

After testing, remove the test repository manually if needed:

```bash
gh repo delete andrii2g/repo-new-test-project --confirm
```

### Skill behavior test

In Codex, from a folder containing a `PLAN.md`, prompt:

```text
Use fast-github-repo. Create a public GitHub repository repo-new-skill-test under andrii2g using the current folder as root. After repository creation, analyze PLAN.md.
```

Expected behavior:

1. Codex invokes `fast-github-repo`.
2. Codex runs `repo-new repo-new-skill-test` before reading `PLAN.md`.
3. Codex reports the GitHub URL.
4. Codex then analyzes `PLAN.md`.

## Acceptance criteria

The project is complete when all criteria are true:

1. `repo-new some-name` creates a public GitHub repository under `andrii2g` by default.
2. `repo-new some-name --private` creates a private repository.
3. `repo-new other-owner/some-name` creates under the specified owner.
4. Existing `README.md` files are preserved.
5. Missing `README.md` files are created with the default template.
6. Initial commit is created when staged changes exist.
7. Existing local commits can be pushed without creating an empty commit.
8. The command refuses to overwrite an existing `origin` remote.
9. The command refuses to operate from a nested folder inside a parent Git repository unless the current folder is its own Git repository.
10. Installer places the command in `~/.local/bin`.
11. Installer creates config in `~/.config/repo-new/config.env`.
12. Installer places the Codex skill in `~/.agents/skills/fast-github-repo`.
13. The README explains Linux setup and Codex skill setup.
14. `bash -n` passes for every shell script.
15. Codex skill instructions clearly say repository creation happens before `PLAN.md` analysis.

## Suggested first commit

```bash
git add .
git commit -m "Initial commit"
gh repo create andrii2g/fast-github-repo --public --source=. --remote=origin --push
```

## Future improvements

Potential future features, not required for the first version:

1. `--no-readme` option.
2. `--readme-template <path>` option.
3. `--gitignore <template>` passthrough.
4. `--license <license>` passthrough.
5. `--topics <topic1,topic2>` support.
6. `repo-new doctor` diagnostics command.
7. `repo-new config set owner <owner>` command.
8. Shell completions.
9. Bats tests.
10. Homebrew or deb package distribution.
