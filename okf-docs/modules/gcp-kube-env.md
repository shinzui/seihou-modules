---
type: SeihouModule
title: gcp-kube-env
description: Checkout-local GCP project and Kubernetes context through direnv, with
  a private kubeconfig and a configurable env filename defaulting to .envrc.local
resource: seihou://seihou-modules/modules/cloud/gcp-kube-env
tags:
- gcp
- kubernetes
- direnv
- environment
status: stable
generated:
  by: seihou-okf-extension/0.16.0.2
seihouMigrationEdges:
- anchor: migration-0_2e_1_2e_1-0_2e_2_2e_0
  from: 0.1.1
  to: 0.2.0
version: 0.2.0
---

# gcp-kube-env

Checkout-local GCP project and Kubernetes context through direnv, with a private kubeconfig and a configurable env filename defaulting to .envrc.local

**Version:** 0.2.0

## When to use

Use this module to generate or manage the files listed under Generation steps.

## How to use

Run from the project directory. Supply the required Variables through Seihou configuration, its prompts or `--var KEY=VALUE`.

If the artifact is not installed, set `REGISTRY_GIT_URL` to the Git URL of its publishing registry and run:

```bash
seihou install "$REGISTRY_GIT_URL" --module gcp-kube-env
```

```bash
seihou run gcp-kube-env --dry-run
seihou run gcp-kube-env
```

Review the planned files and commands in the preview. Applying the plan writes the files, runs the declared commands and records the application in the project manifest.

## Declaration metadata

- description: `Configure a checkout-local GCP project and Kubernetes context through direnv, with a private kubeconfig and a configurable env filename (default .envrc.local), preserving existing settings and global CLI configuration.`

## Dependencies

This module has no dependencies.

## Variables

- `gcp.project` — text, required. Google Cloud project ID for CLOUDSDK_CORE_PROJECT and GOOGLE_CLOUD_PROJECT; independent of the project hosting the cluster.
- `k8s.context` — text, required. Existing local kubectl context to copy into this checkout's private kubeconfig. Credentials must already be available on each machine.
- `env.file` — text, required, default `.envrc.local`. Checkout-root env filename, using letters, digits, dots, underscores, or hyphens; defaults to .envrc.local. Cannot be .envrc, .gitignore, or .direnv.

## Exports

No exports declared.

## Prompts

- `gcp.project` — `Google Cloud project ID?`
- `k8s.context` — `Existing Kubernetes context?`
- `env.file` — `Local env filename?`

## Generation steps

- `Copy` `setup-gcp-kube-env.py` → `scripts/setup-gcp-kube-env.py` — Managed: owned and reconciled by Seihou updates
- `Template` `gcp-kube-env.conf.tpl` → `.seihou/gcp-kube-env/settings.conf` — Managed: owned and reconciled by Seihou updates

## Commands

- `python3 scripts/setup-gcp-kube-env.py` (application command)

## Migrations

<a id="migration-0_2e_1_2e_1-0_2e_2_2e_0"></a>

### 0.1.1 → 0.2.0

From a project with `gcp-kube-env` applied at `0.1.1`, preview the migration to `0.2.0`. Remove `--dry-run` to apply the operations below and advance the recorded version.

```bash
seihou migrate gcp-kube-env --to 0.2.0 --dry-run
```

- move `.seihou/gcp-kube-env.conf` → `.seihou/gcp-kube-env/settings.conf`
