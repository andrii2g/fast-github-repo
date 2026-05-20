# Codex Skill Setup

This repository includes a Codex skill that makes repository creation a deterministic first step.

## Install the skill automatically

Run the installer from the repository root:

```bash
./install.sh --owner your-github-username
```

It installs:

```text
~/.agents/skills/fast-github-repo/SKILL.md
~/.agents/skills/fast-github-repo/agents/openai.yaml
```

Restart Codex if the skill does not appear immediately.

## Manual installation

```bash
mkdir -p ~/.agents/skills
cp -R skill/fast-github-repo ~/.agents/skills/fast-github-repo
```

## Prompt examples

```text
Use fast-github-repo. Create a public GitHub repository your-github-username/my-tool using the current folder as root. After repository creation, analyze PLAN.md.
```

```text
Create repo my-tool first, then analyze PLAN.md.
```

```text
Create a private GitHub repository my-private-tool from this folder.
```

## Required agent behavior

The skill tells Codex to:

1. Create the repository first.
2. Avoid reading `PLAN.md` before repository creation.
3. Avoid generating extra files before repository creation.
4. Run `repo-new <owner>/<repo-name>` or `repo-new <repo-name> --owner <owner>` from the current folder.
5. Continue with `PLAN.md` analysis only after the repository exists and the first push succeeds.
