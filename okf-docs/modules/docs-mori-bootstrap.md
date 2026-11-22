---
type: SeihouModule
title: docs-mori-bootstrap
description: Seed a documentation manifest, associate its documented project and register
  locally with Mori
resource: seihou://seihou-modules/modules/mori/docs-mori-bootstrap
tags:
- docs
- mori
- bootstrap
status: stable
generated:
  by: seihou-okf-extension/0.16.0.2
seihouMigrationEdges: []
version: 0.1.0
---

# docs-mori-bootstrap

Seed a documentation manifest, associate its documented project and register locally with Mori

**Version:** 0.1.0

## When to use

Use this module to generate or manage the files listed under Generation steps.

## How to use

Run from the project directory. Supply the required Variables through Seihou configuration, its prompts or `--var KEY=VALUE`.

If the artifact is not installed, set `REGISTRY_GIT_URL` to the Git URL of its publishing registry and run:

```bash
seihou install "$REGISTRY_GIT_URL" --module docs-mori-bootstrap
```

```bash
seihou run docs-mori-bootstrap --dry-run
seihou run docs-mori-bootstrap
```

Review the planned files and commands in the preview. Applying the plan writes the files, runs the declared commands and records the application in the project manifest.

## Declaration metadata

- description: `Seed a project-owned documentation manifest, associate its documented project and register locally with Mori`

## Dependencies

This module has no dependencies.

## Variables

- `project.name` — text, required, matching `[a-z][a-z0-9-]*`. Documentation project name (independent of the documented project).
- `project.description` — text, required. Description of the documentation project.
- `mori.namespace` — text, required, matching `[a-z][a-z0-9-]*`. Namespace of this documentation project.
- `mori.source-namespace` — text, required, matching `[a-z][a-z0-9-]*`. Namespace of the already registered project being documented.
- `mori.source-project` — text, required, matching `[a-z][a-z0-9-]*`. Name of the already registered project being documented.

## Exports

No exports declared.

## Prompts

- `project.name` — `Documentation project name (independent of the documented project).`
- `project.description` — `Description of the documentation project.`
- `mori.namespace` — `Namespace of this documentation project.`
- `mori.source-namespace` — `Namespace of the already registered project being documented.`
- `mori.source-project` — `Name of the already registered project being documented.`

## Generation steps

- `Copy` `bootstrap-docs.py` → `.seihou/docs-mori-bootstrap/bootstrap-docs.py` — Managed: owned and reconciled by Seihou updates
- `Template` `project.name.conf.tpl` → `.seihou/docs-mori-bootstrap/project.name.conf` — Managed: owned and reconciled by Seihou updates
- `Template` `project.description.conf.tpl` → `.seihou/docs-mori-bootstrap/project.description.conf` — Managed: owned and reconciled by Seihou updates
- `Template` `mori.namespace.conf.tpl` → `.seihou/docs-mori-bootstrap/mori.namespace.conf` — Managed: owned and reconciled by Seihou updates
- `Template` `mori.source-namespace.conf.tpl` → `.seihou/docs-mori-bootstrap/mori.source-namespace.conf` — Managed: owned and reconciled by Seihou updates
- `Template` `mori.source-project.conf.tpl` → `.seihou/docs-mori-bootstrap/mori.source-project.conf` — Managed: owned and reconciled by Seihou updates

## Commands

- `python3 .seihou/docs-mori-bootstrap/bootstrap-docs.py` (application command)

## Removal

- delete `.seihou/docs-mori-bootstrap/bootstrap-docs.py`
- delete `.seihou/docs-mori-bootstrap/project.name.conf`
- delete `.seihou/docs-mori-bootstrap/project.description.conf`
- delete `.seihou/docs-mori-bootstrap/mori.namespace.conf`
- delete `.seihou/docs-mori-bootstrap/mori.source-namespace.conf`
- delete `.seihou/docs-mori-bootstrap/mori.source-project.conf`
