---
type: SeihouModule
title: nagare-docs-config
description: Project-owned protected Nagare Application config with independent service,
  hostname and image values
resource: seihou://seihou-modules/modules/cloud/nagare-docs-config
tags:
- nagare
- docs
- deployment
status: stable
generated:
  by: seihou-okf-extension/0.16.0.2
seihouMigrationEdges: []
version: 0.1.0
---

# nagare-docs-config

Project-owned protected Nagare Application config with independent service, hostname and image values

**Version:** 0.1.0

## When to use

Use this module to generate or manage the files listed under Generation steps.

## How to use

Run from the project directory. Supply the required Variables through Seihou configuration, its prompts or `--var KEY=VALUE`.

If the artifact is not installed, set `REGISTRY_GIT_URL` to the Git URL of its publishing registry and run:

```bash
seihou install "$REGISTRY_GIT_URL" --module nagare-docs-config
```

```bash
seihou run nagare-docs-config --dry-run
seihou run nagare-docs-config
```

Review the planned files and commands in the preview. Applying the plan writes the files, runs the declared commands and records the application in the project manifest.

## Declaration metadata

- description: `Project-owned protected Nagare Application config for an immutable documentation image; independent full domain and service name (Nagare 0.16.2)`

## Dependencies

This module has no dependencies.

## Variables

- `project.name` — text, required, matching `[a-z][a-z0-9-]*`
- `nagare.service-name` — text, required, matching `[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?`
- `nagare.namespace` — text, required, default `personal`, matching `[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?`
- `nagare.domain` — text, required, matching `[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?([.][a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?)+`

## Exports

No exports declared.

## Generation steps

- `Template` `nagare/Config.hs.tpl` → `nagare/Config.hs` — Seed: created once when absent, then project owned; updates and removal preserve it
- `Template` `nagare/README.md.tpl` → `nagare/README.md` — Seed: created once when absent, then project owned; updates and removal preserve it
