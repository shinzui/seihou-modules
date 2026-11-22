---
type: SeihouRecipe
title: openapi-typescript-client-repo
description: Create a folder, scaffold an OpenAPI TypeScript client, and push its
  initial commit to a matching GitHub repository under git.githubOwner
resource: seihou://seihou-modules/recipes/openapi-typescript-client-repo
tags:
- typescript
- openapi
- client
- git
- github
- bootstrap
- context
status: stable
generated:
  by: seihou-okf-extension/0.16.0.2
version: 0.1.1
---

# openapi-typescript-client-repo

Create a folder, scaffold an OpenAPI TypeScript client, and push its initial commit to a matching GitHub repository under git.githubOwner

**Version:** 0.1.1

## When to use

Use this recipe to apply its module composition together.

## How to use

Run from the project directory. Seihou resolves the base recipe and inherited bindings where declared. Supply remaining required inputs through project configuration, prompts or `--var KEY=VALUE`.

If the artifact is not installed, set `REGISTRY_GIT_URL` to the Git URL of its publishing registry and run:

```bash
seihou install "$REGISTRY_GIT_URL" --module openapi-typescript-client-repo
```

```bash
seihou run openapi-typescript-client-repo --dry-run
seihou run openapi-typescript-client-repo
```

Review the composed plan before applying it. The recipe's bindings configure its modules, and the CLI overrides let you choose different values for this run.

## Declaration metadata

- description: `Create <repo.parentDir>/<project.name>, generate an OpenAPI TypeScript client there, and initialize and push a matching GitHub repository under git.githubOwner. The initial commit includes the client and Nix scaffold.`

## Composes

- [openapi-typescript-client-dir](/modules/openapi-typescript-client-dir.md) (declaring registry)
