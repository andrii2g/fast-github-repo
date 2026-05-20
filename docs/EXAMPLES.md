# Examples

## Create a public repository from an empty folder

```bash
mkdir my-tool
cd my-tool
repo-new my-tool
```

Result:

```text
README.md is created
Git repository is initialized
Initial commit is created
GitHub repository is created
origin remote is added
main branch is pushed
```

## Create a private repository

```bash
mkdir secret-tool
cd secret-tool
repo-new secret-tool --private
```

## Use a different owner

```bash
repo-new my-tool --owner some-other-owner
```

Or configure it permanently:

```bash
mkdir -p ~/.config/repo-new
cat > ~/.config/repo-new/config.env <<'CONFIG'
REPO_NEW_OWNER="some-other-owner"
REPO_NEW_VISIBILITY="--public"
REPO_NEW_REMOTE="origin"
REPO_NEW_BRANCH="main"
REPO_NEW_COMMIT_MESSAGE="Initial commit"
CONFIG
```

## Use an owner-qualified repository name

```bash
repo-new andrii2g/my-tool
```

## Add a GitHub repository description

```bash
repo-new my-tool --description "Small automation helper for daily workflows"
```
