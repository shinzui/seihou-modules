---
type: SeihouRecipe
title: kikan-openapi-typescript-client-repo
description: Scaffold a private Kikan OpenAPI TypeScript client repository under shinzui
resource: seihou://seihou-modules/recipes/kikan-openapi-typescript-client-repo
tags:
- kikan
- typescript
- openapi
- client
- git
- github
status: stable
generated:
  by: seihou-okf-extension/0.16.0.2
version: 0.1.0
---

# kikan-openapi-typescript-client-repo

Scaffold a private Kikan OpenAPI TypeScript client repository under shinzui

**Version:** 0.1.0

## When to use

Use this recipe to apply its module composition together.

## How to use

Run from the project directory. Seihou resolves the base recipe and inherited bindings where declared. Supply remaining required inputs through project configuration, prompts or `--var KEY=VALUE`.

If the artifact is not installed, set `REGISTRY_GIT_URL` to the Git URL of its publishing registry and run:

```bash
seihou install "$REGISTRY_GIT_URL" --module kikan-openapi-typescript-client-repo
```

```bash
seihou run kikan-openapi-typescript-client-repo --dry-run
seihou run kikan-openapi-typescript-client-repo
```

Review the composed plan before applying it. The recipe's bindings configure its modules, and the CLI overrides let you choose different values for this run.

## Declaration metadata

- description: `Scaffold a private Kikan OpenAPI TypeScript client repository under shinzui.`

## Extends

[openapi-typescript-client-repo](/recipes/openapi-typescript-client-repo.md) (declaring registry); version >= `0.1.1` and < `0.2.0`. Selected from the source's default-branch HEAD; no historical tag search. This page documents the declared child; inherited declarations are not expanded.

## Composes

Uses its inherited members without adding modules.

## Inherited module overrides

- `openapi-typescript-client-dir` (with `git.githubOwner` = `shinzui`, `git.githubVisibility` = `private`)

## Override rules

The oldest base supplies the primary module. Child literals override ancestor literals globally by variable name; defaults remain fallbacks. Explicit module overrides replace selected keys without adding instances. Prompt overrides replace inherited questions in place; new prompts append.

## Variables

- `git.githubOwner` — text, required, default `shinzui`, matching `^shinzui$`. Fixed for Kikan client repositories.
- `git.githubVisibility` — text, required, default `private`, matching `^private$`. Fixed for Kikan client repositories.
