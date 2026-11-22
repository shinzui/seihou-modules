---
type: SeihouModule
title: openapi-typescript-client
description: Reusable ESM TypeScript 7 client with Orval generation, standard typed
  fetch output, and project-owned Bun workflows on nix-bun-flake
resource: seihou://seihou-modules/modules/typescript/openapi-typescript-client
tags:
- typescript
- bun
- openapi
- orval
- client
- nix
status: stable
generated:
  by: seihou-okf-extension/0.16.0.2
seihouMigrationEdges: []
version: 0.3.0
---

# openapi-typescript-client

Reusable ESM TypeScript 7 client with Orval generation, standard typed fetch output, and project-owned Bun workflows on nix-bun-flake

**Version:** 0.3.0

## When to use

Use this module to generate or manage the files listed under Generation steps.

## How to use

Run from the project directory. Supply the required Variables through Seihou configuration, its prompts or `--var KEY=VALUE`.

If the artifact is not installed, set `REGISTRY_GIT_URL` to the Git URL of its publishing registry and run:

```bash
seihou install "$REGISTRY_GIT_URL" --module openapi-typescript-client
```

```bash
seihou run openapi-typescript-client --dry-run
seihou run openapi-typescript-client
```

Review the planned files and commands in the preview. Applying the plan writes the files, runs the declared commands and records the application in the project manifest.

## Declaration metadata

- description: `Generate a standard typed Orval fetch client with ESM TypeScript 7 builds and project-owned Bun workflows`

## Dependencies

- [nix-bun-flake](/modules/nix-bun-flake.md) (declaring registry) (with `bun.starter-files` = `false`, `nix.package-module` = `nix/openapi-typescript-client.nix`, `nix.pre-commit` = `false`)

## Variables

- `project.name` — text, required, matching `[a-z][a-z0-9-]*`
- `project.description` — text, required
- `openapi.schema` — text, required, default `openapi.yaml`, matching `([A-Za-z0-9][A-Za-z0-9_-]*/)*[A-Za-z0-9][A-Za-z0-9_-]*[.](yaml|yml|json)`. Local OpenAPI document. Custom paths must already exist; only the default openapi.yaml is seeded.
- `mori.generate` — boolean, optional, default `false`. Seed an initial mori.dhall describing the client and its OpenAPI source; does not register the project.
- `mori.namespace` — text, optional, matching `[a-z][a-z0-9-]*`. Client project's Mori namespace; required when mori.generate=true.
- `mori.source-namespace` — text, optional, matching `[a-z][a-z0-9-]*`. Mori namespace of the project providing the OpenAPI schema; required when mori.generate=true.
- `mori.source-project` — text, optional, matching `[a-z][a-z0-9-]*`. Mori project name of the API provider (without its namespace); required when mori.generate=true.

## Exports

No exports declared.

## Prompts

- `mori.namespace` — `Mori namespace for this client?` — when `Eq mori.generate true`
- `mori.source-namespace` — `Mori namespace of the OpenAPI source project?` — when `Eq mori.generate true`
- `mori.source-project` — `Mori project name of the OpenAPI provider (without namespace)?` — when `Eq mori.generate true`

## Generation steps

- `Template` `package.json.tpl` → `package.json` — Seed: created once when absent, then project owned; updates and removal preserve it
- `Copy` `tsconfig.json` → `tsconfig.json` — Seed: created once when absent, then project owned; updates and removal preserve it
- `Copy` `tsconfig.build.json` → `tsconfig.build.json` — Seed: created once when absent, then project owned; updates and removal preserve it
- `Copy` `justfile` → `justfile` — Seed: created once when absent, then project owned; updates and removal preserve it
- `Copy` `oxlintrc.json` → `.oxlintrc.json` — Seed: created once when absent, then project owned; updates and removal preserve it
- `Copy` `oxfmtrc.json` → `.oxfmtrc.json` — Seed: created once when absent, then project owned; updates and removal preserve it
- `Copy` `orval.config.ts` → `orval.config.ts` — Seed: created once when absent, then project owned; updates and removal preserve it
- `Copy` `redocly.yaml` → `redocly.yaml` — Seed: created once when absent, then project owned; updates and removal preserve it
- `Copy` `src/index.ts` → `src/index.ts` — Seed: created once when absent, then project owned; updates and removal preserve it
- `Copy` `src/client.ts` → `src/client.ts` — Seed: created once when absent, then project owned; updates and removal preserve it
- `Copy` `scripts/compiler.ts` → `scripts/compiler.ts` — Seed: created once when absent, then project owned; updates and removal preserve it
- `Template` `scripts/generate.ts.tpl` → `scripts/generate.ts` — Seed: created once when absent, then project owned; updates and removal preserve it
- `Copy` `tests/client.test.ts` → `tests/client.test.ts` — when `Eq openapi.schema "openapi.yaml"` — Seed: created once when absent, then project owned; updates and removal preserve it
- `Copy` `tests/types.ts` → `tests/types.ts` — when `Eq openapi.schema "openapi.yaml"` — Seed: created once when absent, then project owned; updates and removal preserve it
- `Template` `README.md.tpl` → `README.md` — Seed: created once when absent, then project owned; updates and removal preserve it
- `Template` `mori.dhall.tpl` → `mori.dhall` — when `Eq mori.generate true` — Seed: created once when absent, then project owned; updates and removal preserve it
- `Copy` `openapi.yaml` → `openapi.yaml` — when `Eq openapi.schema "openapi.yaml"` — Seed: created once when absent, then project owned; updates and removal preserve it
- `Copy` `nix/openapi-typescript-client.nix` → `nix/openapi-typescript-client.nix` — Managed: owned and reconciled by Seihou updates
- `Copy` `gitignore-client` → `.gitignore` (appends one line to a file another module owns, if absent) — Managed: owned and reconciled by Seihou updates

## Removal

- delete `nix/openapi-typescript-client.nix`
