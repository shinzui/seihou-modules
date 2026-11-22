---
type: SeihouRecipe
title: docs-microapp-labs
description: Documentation reader and protected Nagare configuration with a native
  image and two-review deployment workflow
resource: seihou://seihou-modules/recipes/docs-microapp-labs
tags:
- docs
- nagare
- labs
- recipe
status: stable
generated:
  by: seihou-okf-extension/0.16.0.2
version: 0.1.0
---

# docs-microapp-labs

Documentation reader and protected Nagare configuration with a native image and two-review deployment workflow

**Version:** 0.1.0

## When to use

Use this recipe to apply its module composition together.

## How to use

Run from the project directory. Seihou resolves the base recipe and inherited bindings where declared. Supply remaining required inputs through project configuration, prompts or `--var KEY=VALUE`.

If the artifact is not installed, set `REGISTRY_GIT_URL` to the Git URL of its publishing registry and run:

```bash
seihou install "$REGISTRY_GIT_URL" --module docs-microapp-labs
```

```bash
seihou run docs-microapp-labs --dry-run
seihou run docs-microapp-labs
```

Review the composed plan before applying it. The recipe's bindings configure its modules, and the CLI overrides let you choose different values for this run.

## Declaration metadata

- description: `Documentation reader and protected Nagare configuration, without GitHub creation or live deployment`

## Composes

- [docs-microapp](/modules/docs-microapp.md) (declaring registry)
- [nagare-docs-config](/modules/nagare-docs-config.md) (declaring registry)
