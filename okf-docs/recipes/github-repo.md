---
type: SeihouRecipe
title: github-repo
description: Prompt for a parent directory and folder name, create the folder, and
  run git-init inside it so it becomes a git repo with a matching GitHub repo under
  the context's git.githubOwner
resource: seihou://seihou-modules/recipes/github-repo
tags:
- git
- github
- bootstrap
- context
status: stable
generated:
  by: seihou-okf-extension/0.16.0.2
version: 0.1.0
---

# github-repo

Prompt for a parent directory and folder name, create the folder, and run git-init inside it so it becomes a git repo with a matching GitHub repo under the context's git.githubOwner

**Version:** 0.1.0

## When to use

Use this recipe to apply its module composition together.

## How to use

Run from the project directory. Seihou resolves the base recipe and inherited bindings where declared. Supply remaining required inputs through project configuration, prompts or `--var KEY=VALUE`.

If the artifact is not installed, set `REGISTRY_GIT_URL` to the Git URL of its publishing registry and run:

```bash
seihou install "$REGISTRY_GIT_URL" --module github-repo
```

```bash
seihou run github-repo --dry-run
seihou run github-repo
```

Review the composed plan before applying it. The recipe's bindings configure its modules, and the CLI overrides let you choose different values for this run.

## Declaration metadata

- description: ``Create a new, empty project directory and turn it into a git repository with a matching GitHub repo. Prompts for the parent directory and the folder name, creates `<repo.parentDir>/<repo.name>`, and runs `git-init` inside it with `git.createGithub=true` and `git.repoName` bound to the folder name. The GitHub user or organization comes from `git.githubOwner`, so per-context config (`seihou config set git.githubOwner <org-or-user> --context <ctx>`) together with `--context` / `SEIHOU_CONTEXT` / `seihou context default` decides where the repo is created.``

## Composes

- [repo-dir](/modules/repo-dir.md) (declaring registry)
