---
type: SeihouRecipe
title: haskell-library-repo
description: 'Bootstrap a single-package Haskell library in a fresh git repo: applies
  haskell-library (which pulls in nix-haskell-flake) and then git-init last so the
  initial commit captures the full scaffold'
resource: seihou://seihou-modules/recipes/haskell-library-repo
tags:
- haskell
- library
- git
- bootstrap
status: stable
generated:
  by: seihou-okf-extension/0.16.0.2
version: 0.1.0
---

# haskell-library-repo

Bootstrap a single-package Haskell library in a fresh git repo: applies haskell-library (which pulls in nix-haskell-flake) and then git-init last so the initial commit captures the full scaffold

**Version:** 0.1.0

## When to use

Use this recipe to apply its module composition together.

## How to use

Run from the project directory. Seihou resolves the base recipe and inherited bindings where declared. Supply remaining required inputs through project configuration, prompts or `--var KEY=VALUE`.

If the artifact is not installed, set `REGISTRY_GIT_URL` to the Git URL of its publishing registry and run:

```bash
seihou install "$REGISTRY_GIT_URL" --module haskell-library-repo
```

```bash
seihou run haskell-library-repo --dry-run
seihou run haskell-library-repo
```

Review the composed plan before applying it. The recipe's bindings configure its modules, and the CLI overrides let you choose different values for this run.

## Declaration metadata

- description: ``Bootstrap a single-package Haskell library in a fresh git repository. Composes `haskell-library` (which pulls in `nix-haskell-flake` to provide the dev shell) with `git-init`; seihou's planner runs all file generation before any commands, so the resulting `git init` + initial commit captures the full scaffold in one shot. When `git.createGithub` is true, git-init will also prompt for `git.repoName` and push to GitHub via `gh repo create` — typically you'd answer with the same value as `project.name`.``

## Composes

- [haskell-library](/modules/haskell-library.md) (declaring registry)
- [git-init](/modules/git-init.md) (declaring registry)
