---
name: fast-github-repo
description: Quickly create a public or private GitHub repository from the current folder before reading PLAN.md or analyzing project files. Use when the user asks to create, initialize, publish, push, or set up a GitHub repository.
---

# Fast GitHub Repository Skill

Use this skill when the user wants to create a GitHub repository from the current working directory.

## Primary rule

Repository creation is the first action. Do not inspect, summarize, read, or analyze `PLAN.md` before repository creation unless the user explicitly asks for analysis before creating the repository.

## Expected local command

Use the installed local command:

```bash
repo-new <repo-name>
```

For private repositories:

```bash
repo-new <repo-name> --private
```

If the user provides an owner-qualified name, use it exactly:

```bash
repo-new <owner>/<repo-name>
```

## How to choose the repository name

1. If the prompt includes an explicit repository name, use that exact name.
2. If the prompt does not include a repository name, derive it from the current folder name.
3. Do not ask for confirmation unless the repository name is impossible to infer.

## Visibility

- Default visibility is public.
- Use private only when the user explicitly asks for a private repository.

## Required behavior

1. Run the command from the current working directory.
2. Do not generate extra files before running `repo-new`.
3. Do not create a license, `.gitignore`, starter code, issues, labels, releases, project boards, or CI files unless the user explicitly asks.
4. Let `repo-new` create the default `README.md` if one does not already exist.
5. Let `repo-new` initialize Git, commit files, create the remote GitHub repository, add `origin`, and push.
6. After success, report the repository URL.
7. Only after success, continue with the user's next requested task, such as analyzing `PLAN.md`.

## Failure handling

If `repo-new` fails:

1. Report the exact command that was run.
2. Report the exact error message.
3. Do not silently switch to a slower manual workflow unless the user asks for fallback repair.
4. If the error is authentication-related, tell the user to run:

```bash
gh auth login
```

5. If the error is that the repository already exists, stop and report that the repository name is already taken under the selected owner.

## Example prompts this skill should handle

```text
Create repo some-name first, then analyze PLAN.md.
```

```text
Use fast-github-repo. Create a public repository my-new-tool under andrii2g from the current folder.
```

```text
Create private GitHub repo secret-tool and push this folder.
```
