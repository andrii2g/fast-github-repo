# Examples

## Create a public repository from an empty folder

```bash
mkdir my-tool
cd my-tool
repo-new my-tool --owner your-github-username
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
repo-new secret-tool --private --owner your-github-username
```

## Use a different owner

```bash
repo-new my-tool --owner some-other-owner
```

## Use an owner-qualified repository name

```bash
repo-new your-github-username/my-tool
```

## Add a GitHub repository description

```bash
repo-new my-tool --owner your-github-username --description "Small automation helper for daily workflows"
```
