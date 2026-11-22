---
type: SeihouBlueprint
title: fix-nix-haskell-flake-customizations
description: 'Agent-driven, in-place remediation of a repo that already consumes the
  nix-haskell-flake seihou module: upgrades the module to its latest version (seihou
  migrate + seihou run --force) and relocates every local edit made directly to a
  seihou-managed file into its unmanaged, upgrade-safe home — extra dev-shell tools
  in nix/haskell.nix move to flake.module.nix via haskellProject.extraDevPackages,
  custom .envrc exports move to .envrc.local, and extra process-compose processes
  move to process-compose.override.yaml — git-tracking the files Nix needs to see
  and proving dev-shell parity with nix print-dev-env; reviews and verifies but never
  commits'
resource: seihou://seihou-modules/blueprints/fix-nix-haskell-flake-customizations
tags:
- haskell
- nix
- flake
- flake-parts
- seihou
- migration
- devshell
status: stable
generated:
  by: seihou-okf-extension/0.16.0.2
seihouMigrationEdges: []
version: 0.2.0
---

# fix-nix-haskell-flake-customizations

Agent-driven, in-place remediation of a repo that already consumes the nix-haskell-flake seihou module: upgrades the module to its latest version (seihou migrate + seihou run --force) and relocates every local edit made directly to a seihou-managed file into its unmanaged, upgrade-safe home — extra dev-shell tools in nix/haskell.nix move to flake.module.nix via haskellProject.extraDevPackages, custom .envrc exports move to .envrc.local, and extra process-compose processes move to process-compose.override.yaml — git-tracking the files Nix needs to see and proving dev-shell parity with nix print-dev-env; reviews and verifies but never commits

**Version:** 0.2.0

## When to use

Use this blueprint when you want an agent to carry out the task under Agent prompt.

## How to use

Run from the target project directory with an authenticated Seihou agent provider. Supply the declared variables and prompt answers. Review Base modules, Reference files and Tools before starting.

If the artifact is not installed, set `REGISTRY_GIT_URL` to the Git URL of its publishing registry and run:

```bash
seihou install "$REGISTRY_GIT_URL" --module fix-nix-haskell-flake-customizations
```

```bash
seihou agent run fix-nix-haskell-flake-customizations
```

Seihou applies the declared base modules, prepares the reference files and starts an agent session with the rendered task and tool permissions.

## Declaration metadata

- description: `Agent-driven, in-place remediation of a repo that already consumes the nix-haskell-flake seihou module: upgrades the module to its latest version (seihou migrate + seihou run --force) and relocates every local edit made directly to a seihou-managed file into its unmanaged, upgrade-safe home — extra dev-shell tools in nix/haskell.nix move to flake.module.nix via haskellProject.extraDevPackages, custom .envrc exports move to .envrc.local, and extra process-compose processes move to process-compose.override.yaml — git-tracking the files Nix needs to see and proving dev-shell parity with nix print-dev-env. Reviews and verifies but never commits.`

## Base modules

This blueprint declares no base modules.

## Agent prompt

````text
# Fix this repo's nix-haskell-flake customizations and upgrade the module

You are remediating **this** repository, which already consumes the
`nix-haskell-flake` **seihou module**. Two things are usually wrong at once and
you fix both, in place:

1. The module is pinned to an **old version**, so it has a pending upgrade.
2. Local edits were made **directly to seihou-managed files** — most often
   `nix/haskell.nix` (extra dev-shell packages added inline to `baseDevPackages`,
   a tweaked `shellHook`, a secondary GHC, etc.), but also `.envrc` (custom
   `export`s / direnv logic) and `process-compose.yaml` (extra processes).
   Because those files are regenerated on every `seihou run`, each edit
   resurfaces as a conflict on every upgrade and risks being silently lost.

The fix is to **upgrade the module** and **relocate every local edit out of the
managed files into its unmanaged, upgrade-safe home**, so the managed files
return to pristine content and the customization survives all future template
upgrades without conflict. Each managed file has a dedicated home:

| Local edit in…            | Relocate to (unmanaged)          | Mechanism                             |
| ------------------------- | -------------------------------- | ------------------------------------- |
| `nix/haskell.nix` (tools) | `flake.module.nix`               | `haskellProject.extraDevPackages`     |
| `.envrc` (env exports)    | `.envrc.local`                   | sourced last, after `eval "$shellHook"` |
| `process-compose.yaml`    | `process-compose.override.yaml`  | auto-merged over the base at load     |

This is a blueprint, not a mechanical transform. Each repo has different local
edits. Your job is to **read what this repo actually changed**, carry **every**
customization across losing none, and **prove** the dev shell is unchanged.

## Critical rules (read first)

- **Never commit and never push.** You fix files in place and stage the new
  `flake.module.nix`; a human reviews the diff and commits. Do not run
  `git commit` or `git push`. `git add`/`git add -N`, `git status`, `git diff`
  are allowed (staging is required — see the git-tracking rule below).
- **Nix flakes only see git-tracked files.** This is the single most important
  learning and the easiest mistake to make. A brand-new, untracked
  `flake.module.nix` is **invisible** to Nix: `flake.nix`'s
  `builtins.pathExists ./flake.module.nix` import guard evaluates against the
  copy of the repo in the Nix store, which excludes untracked files, so it
  returns `false` and your customization is **silently dropped** with no error.
  You **must** `git add` (or `git add -N`) `flake.module.nix` before it takes
  effect. Always verify with `nix print-dev-env` afterward — never assume. The
  same rule keeps `flake.lock` tracked: the module derives the whole lock from
  one rev-pinned base flake, and an untracked `flake.lock` is invisible to Nix,
  so `use flake` silently re-resolves every input to its latest upstream (the
  generated `.envrc` guards against exactly this — do not defeat it).
- **`.envrc.local` is the exception — it must NOT be git-tracked.** It is read
  by direnv directly, not evaluated by Nix, and the module gitignores both
  `.envrc` and `.envrc.local`. It takes effect the moment it exists (the managed
  `.envrc` runs `source_env_if_exists .envrc.local` and `watch_file`s it);
  `git add` is neither needed nor wanted. Likewise `process-compose.override.yaml`
  is merged by process-compose at load time, independent of Nix — track it only
  so a teammate gets it, never for it to take effect.
- **Preserve every customization.** Do not drop a single extra dev-shell tool,
  shellHook line, secondary GHC, or package tweak. When unsure, carry it over
  and note it.
- **Never edit Haskell source.** The flake/dev-shell fix is your only job.

## Reference material

The blueprint's `files/` directory is mounted read-only and listed under
"## Reference Files":

- `flake.module.nix` — the **unmanaged** target file. Shows the
  `haskellProject.extraDevPackages` pattern plus commented examples for a
  project-defined `packages.default` and treefmt overrides, and documents the
  git-tracking requirement in its header.

## Background: the module's design

`nix-haskell-flake` generates `flake.nix` and `nix/{haskell,treefmt,pre-commit}.nix`
as **seihou-managed** files (regenerated by `seihou run`, so edits there
conflict on upgrade). For project-specific extension it ships
`flake.module.nix.example` and has `flake.nix` conditionally import
`./flake.module.nix` when present:

```nix
imports = [ ./nix/haskell.nix ./nix/treefmt.nix ./nix/pre-commit.nix ]
  ++ nixpkgs.lib.optional (builtins.pathExists ./flake.module.nix) ./flake.module.nix;
```

`nix/haskell.nix` declares a per-system option `haskellProject.extraDevPackages`
and threads it into the dev shell:

```nix
extraNativeBuildInputs = baseDevPackages ++ config.haskellProject.extraDevPackages;
```

So **extra dev-shell tools belong in `flake.module.nix`**, set as
`haskellProject.extraDevPackages`, not inline in `baseDevPackages`. That is the
canonical, conflict-free home and where you move things to.

The module ships two more unmanaged extension points for edits that do not
belong in a flake-parts module:

- **`.envrc.local`** — the managed `.envrc` ends with
  `source_env_if_exists .envrc.local`, sourced *after* `eval "$shellHook"`, so
  it can read anything the dev shell exported (e.g.
  `export MY_URL="${PG_CONNECTION_STRING}"`). Project-specific direnv exports
  and logic that used to be hand-added to `.envrc` move here. Use direnv/bash
  syntax, not a static `KEY=VALUE` dotenv file. It is gitignored and read by
  direnv, not Nix (see Critical rules).
- **`process-compose.override.yaml`** — process-compose auto-merges a sibling
  override file over the generated `process-compose.yaml` with no extra flags
  (maps merge by key, lists append, scalars replace). Extra processes hand-added
  to `process-compose.yaml` move here.

One input is **module-owned, not consumer-added**: the shared Haskell patch
registry `haskell-nix`. Do **not** add it to `flake.nix` by hand — set
`nix.haskell-nix = true` (a module variable) and the template emits the
rev-pinned `inputs.haskell-nix` for you, kept on the same `haskell-nix-dev` and
`nixpkgs` as everything else. Consume it from `flake.module.nix` via
`inputs.haskell-nix.lib.haskellExtension` (see the reference file). A brand-new
input the module does *not* own still has to go in `flake.nix`'s top-level
`inputs` by hand (a Nix requirement), which is the one edit that conflicts on a
future migration.

## How to proceed

### 1. Assess current state

From the repo root, establish the facts before changing anything:

- `seihou status` — confirm `nix-haskell-flake` is applied, note its current
  version, and read the per-file column: files marked **`modified by user`** are
  the local edits you must preserve. Expect `nix/haskell.nix`, and check
  `.envrc` and `process-compose.yaml` too — each has its own relocation home
  (see the table above). Note that `flake.lock` and `flake.nix` also commonly
  show as modified after a stale pin; those are managed and are simply
  regenerated by the upgrade, not relocated.
- `seihou migrate nix-haskell-flake --dry-run` — see the target version and
  whether the migration has file-layout ops (usually **0 ops**; these upgrades
  are content-only) or conflicts.
- `seihou diff` — the precise set of managed files that differ from the manifest
  baseline (the human edits).
- For each `modified by user` file, capture the **exact** local delta. Back up
  the current content (e.g. `cp nix/haskell.nix /tmp/haskell.nix.local.bak`,
  `cp .envrc /tmp/envrc.local.bak`, `cp process-compose.yaml /tmp/pc.local.bak`)
  so you can diff and re-apply after regeneration. Identify precisely which lines
  are the user's additions versus generated template content — commonly a few
  extra `pkgs.<tool>` entries in `baseDevPackages` with a comment, a custom
  `export` in `.envrc`, or an added process block in `process-compose.yaml`.

### 2. Record the pre-change dev shell (baseline for parity)

You will prove the dev shell is unchanged, so capture its contents **now**,
while the customization is still live in `nix/haskell.nix`:

```
nix print-dev-env --accept-flake-config 2>/dev/null \
  | grep -oE '/nix/store/[a-z0-9]*-<tool>[^"'"'"' :]*' | sort -u
```

Do this for each relocated tool (e.g. `rdkafka`, `just`, `sqlite`). Record the
store paths — the dev `-dev` output with its `include` and `lib/pkgconfig`
entries is the meaningful signal that a C library is actually wired in.

### 3. Upgrade the module

- `seihou migrate nix-haskell-flake` — applies the (usually no-op) migration and
  records the version bump in the manifest.
- `seihou run nix-haskell-flake --dry-run` — preview the content regeneration.
  The `modified by user` file(s) show as `[conflict]`; managed files you did not
  touch show `[unchanged]`/`[modified]`. Confirm the only conflicts are the
  files you backed up in step 1.
- Note any **new variables** the newer module version introduces (e.g.
  `nix.builtin-package`, `nix.redis`, `nix.clickhouse`, `nix.kafka`,
  `nix.pg-database`, `nix.pg-extensions`, `nix.haskell-nix`,
  `nix.fourmolu-ghc-opts`, `ghc.secondary`) and their resolved defaults, so
  regeneration does not silently drop a block you rely on, or silently add one
  you do not want. Two defaults bite most often:
  - `nix.builtin-package` defaults to `true` and keeps the
    `packages.default = callCabal2nix project.name self` build. A **dev-shell-only**
    repo, or a **multi-package** repo with no single cabal file matching
    `project.name` at the root, wants this **`false`** — otherwise regeneration
    emits a `packages.default` the repo cannot build (or that collides with a
    project-defined one). Pass `--var nix.builtin-package=false` on the `run`
    below when that is the case.
  - `nix.haskell-nix` defaults to `false`. Set it `true` only if the repo builds
    on the shared patch registry; it makes the module add the rev-pinned
    `inputs.haskell-nix` for you (never add that input by hand).
- `seihou run nix-haskell-flake --force` — regenerate all managed files at the
  new version. This overwrites your inline edits in `nix/haskell.nix` (that is
  intended — you are about to move them to their proper home). Afterward
  `seihou diff` should report "No changes since last generation".

### 4. Relocate the customization into flake.module.nix

- If `flake.module.nix` does not exist, create it (model it on the reference and
  on `flake.module.nix.example` in the repo). If it already exists, extend it.
- Move each local edit to its canonical home:
  - **Extra dev-shell packages** → `haskellProject.extraDevPackages = [ … ];`
    inside `perSystem = { pkgs, config, ... }: { … }`. Carry the explanatory
    comment across too.
  - A **project-defined package build** (rare) → set `nix.builtin-package` to
    false via `seihou run … --var nix.builtin-package=false` and define
    `packages.default` in `flake.module.nix` (see the reference), to avoid a
    duplicate `packages.default` flake-parts evaluation error.
  - **Custom `.envrc` exports / direnv logic** → a new (or extended)
    `.envrc.local`. Keep the repo's own `export`s and hooks; drop nothing that
    was hand-added. Because `.envrc.local` is sourced after `eval "$shellHook"`,
    it may reference dev-shell exports (`PG_CONNECTION_STRING`, `PGHOST`, …). Do
    **not** git-add it (see Critical rules).
  - **Extra `process-compose.yaml` processes** → `process-compose.override.yaml`
    (copy `process-compose.override.yaml.example` if present). The override is
    merged over the base, so include only the added/changed processes, keyed to
    match; `depends_on` may reference base processes (`postgres`, etc.).
  - **shellHook / other managed-file tweaks** that have no dedicated home:
    prefer a real module option or one of the unmanaged homes if one fits;
    otherwise flag it for the human — some edits legitimately belong upstream in
    the module, not in a consumer repo. (A `shellHook` that only exports env can
    often move to `.envrc.local` instead.)
- The `--force` regen already restored every managed file to pristine content;
  confirm `seihou status` shows `nix/haskell.nix`, `.envrc`, and
  `process-compose.yaml` as `unchanged` (the only expected non-`unchanged`
  entries are your new unmanaged files: `flake.module.nix`, `.envrc.local`,
  `process-compose.override.yaml`).

### 5. Make the new file visible to Nix, then verify parity

**Stage `flake.module.nix` — this is mandatory, not optional:**

```
git add flake.module.nix
```

Without this, Nix ignores the file and the relocated customization vanishes
from the dev shell with no error (see Critical rules). `git add -N` is the
minimum (intent-to-add makes it visible for evaluation); a normal `git add` is
fine and expected since a human commits next. Also confirm `flake.lock` is still
tracked (`git ls-files --error-unmatch flake.lock`).

Do **not** `git add .envrc.local` — it is gitignored and read by direnv, not
Nix, so it takes effect as soon as it exists. `process-compose.override.yaml`
similarly needs no staging to work, though you may `git add` it so a teammate
receives it.

Then re-capture the dev shell and **diff against the step-2 baseline**:

```
nix print-dev-env --accept-flake-config 2>/dev/null \
  | grep -oE '/nix/store/[a-z0-9]*-<tool>[^"'"'"' :]*' | sort -u
```

The store paths for every relocated tool **must match** the baseline exactly —
same `-dev` output, same `include` and `lib/pkgconfig` entries. If a tool is now
**absent**, the relocation did not take effect: the overwhelmingly common cause
is that `flake.module.nix` is not git-tracked — check `git status` and
`git add` it. Do not accept "the shell still opens" as success; a missing C
library only fails later at link time.

Also confirm the flake still evaluates cleanly (no duplicate `packages.default`,
no eval error):

```
nix eval --accept-flake-config .#devShells.<system>.default --apply 'd: d.name'
```

If you relocated `.envrc` exports, verify each one is present in the loaded
environment (direnv sources `.envrc.local` after the shellHook):

```
direnv exec . sh -c 'echo "$MY_VAR"'
```

If you relocated process-compose processes, confirm the merge resolves — the
added process must appear in the effective config:

```
process-compose config --no-server 2>/dev/null | grep <process-name>
```

### 6. Hand off

When every managed file (`nix/haskell.nix`, `.envrc`, `process-compose.yaml`) is
back to `unchanged`, each relocated customization sits in its unmanaged home
(`flake.module.nix` git-tracked; `.envrc.local` and any
`process-compose.override.yaml` present), and the dev-shell store paths match the
baseline, summarize for the human reviewer:

- the module version bump (old → new) and whether the migration had ops;
- each customization you relocated and where it landed;
- the before/after `nix print-dev-env` store paths proving dev-shell parity;
- any new module variables and their resolved values;
- anything you could not resolve or that likely belongs upstream in the module.

Do **not** commit or push. The human reviews the diff and commits. Leave
`flake.module.nix` staged so their `nix build`/review sees it.
````

## Reference files

- `flake.module.nix` - Reference for the UNMANAGED flake.module.nix: a flake-parts module that sets haskellProject.extraDevPackages (the option declared by nix/haskell.nix) to the project's extra dev-shell tools, plus commented examples for a project-defined packages.default (when nix.builtin-package is false) and treefmt overrides. The header documents the hard requirement that this file be git-tracked, since Nix flakes ignore untracked files.

## Tools

- `Read`
- `Write`
- `Edit`
- `Glob`
- `Grep`
- `Bash(seihou *)`
- `Bash(nix *)`
- `Bash(ls *)`
- `Bash(cat *)`
- `Bash(pwd)`
- `Bash(find *)`
- `Bash(cp *)`
- `Bash(mv *)`
- `Bash(mkdir *)`
- `Bash(git status*)`
- `Bash(git diff*)`
- `Bash(git log*)`
- `Bash(git add*)`
- `Bash(git rev-parse*)`


Blueprint runs also pre-approve Seihou setup tools.
