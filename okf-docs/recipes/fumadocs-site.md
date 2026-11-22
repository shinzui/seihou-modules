---
type: SeihouRecipe
title: fumadocs-site
description: Apply container-enabled Fumadocs, external writing skills and local Mori
  registration inside an existing checkout
resource: seihou://seihou-modules/recipes/fumadocs-site
tags:
- docs
- fumadocs
- container
- mori
- recipe
status: stable
generated:
  by: seihou-okf-extension/0.16.0.2
version: 0.1.0
---

# fumadocs-site

Apply container-enabled Fumadocs, external writing skills and local Mori registration inside an existing checkout

**Version:** 0.1.0

## When to use

Use this recipe to apply its module composition together.

## How to use

Run from the project directory. Seihou resolves the base recipe and inherited bindings where declared. Supply remaining required inputs through project configuration, prompts or `--var KEY=VALUE`.

If the artifact is not installed, set `REGISTRY_GIT_URL` to the Git URL of its publishing registry and run:

```bash
seihou install "$REGISTRY_GIT_URL" --module fumadocs-site
```

```bash
seihou run fumadocs-site --dry-run
seihou run fumadocs-site
```

Review the composed plan before applying it. The recipe's bindings configure its modules, and the CLI overrides let you choose different values for this run.

## Declaration metadata

- description: `Container-enabled Fumadocs, technical writing skills from agent-seihou and local Mori registration`

## Composes

- [fumadocs](/modules/fumadocs.md) (declaring registry) (with `docs.container` = `true`, `nix.bun2nix` = `true`, `nix.package-module` = `nix/fumadocs-container.nix`)
- `technical-docs` (not linked in this registry) from `https://github.com/shinzui/agent-seihou.git`
- [docs-mori-bootstrap](/modules/docs-mori-bootstrap.md) (declaring registry)
