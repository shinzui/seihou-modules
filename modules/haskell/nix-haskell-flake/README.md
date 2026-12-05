# nix-haskell-flake

> Modular [flake-parts](https://flake.parts) Nix flake for Haskell projects on the `haskell-nix-dev` base flake (prebuilt GHC/HLS/cabal toolchains). Module-owned inputs are rev-pinned or follow that base, producing one exact lock across feature combinations. Base wiring and dependent scaffold package outputs live in managed `nix/*.nix` modules, while user customizations stay in an unmanaged `flake.module.nix`. Includes toggleable local services, treefmt-nix, and pre-commit hooks.

**Version:** `0.40.1`

## Overview

Generates a reproducible Nix development environment for a Haskell project, structured as a
[flake-parts](https://flake.parts) flake so the seihou-managed surface stays small and
regenerates cleanly across upgrades.

The generated `flake.nix` is a thin, stable **stub**: it declares inputs, calls
`flake-parts.lib.mkFlake`, and imports a handful of modules. All real wiring lives in
`nix/*.nix` modules, and the toolchain itself lives in the `haskell-nix-dev` base flake
(`github:shinzui/haskell-nix-dev`) — so:

- Toolchain inputs follow one rev-pinned `haskell-nix-dev`; the shared `haskell-nix` registry,
  `redpanda-container`, `nix2container` and the `okf` CLI are also rev-pinned by the module. Every module-owned input is always
  declared, while feature toggles control imports and generated files. Two projects on the same
  module version therefore get **byte-identical locks and one shared store closure** without a
  first-run lock rewrite. See [Reproducible locks](#reproducible-locks).
- Bare devShells are built from the base flake's `lib.${system}.mkDevShell` (GHC + `cabal` + HLS;
  HLS prebuilt from the base flake's cache once published, rather than compiled from source).
- Production packages use `haskellProject.applicationScope`; runtime mode shares that checked scope with the primary shell.

### Generated layout

```
flake.nix                  # seihou-managed stub: inputs + mkFlake + imports
flake.lock                 # seihou-managed seed; derivable from flake.nix (see below)
nix/
  haskell.nix              # seihou-managed: devShells (mkDevShell) + package (callCabal2nix)
  <package-module>.nix     # optional, managed by a dependent scaffold module
  treefmt.nix              # seihou-managed: treefmt-nix flake-parts module   (nix.treefmt)
  pre-commit.nix           # seihou-managed: git-hooks flake-parts module     (nix.pre-commit)
  redpanda.nix             # optional project-local Redpanda scripts          (nix.redpanda)
flake.module.nix.example   # template you copy to flake.module.nix (see "Extending")
process-compose.yaml       # (nix.process-compose)
.envrc                     # watches imported modules, then loads the dev shell
.gitignore
```

The generated `.envrc` explicitly watches `nix/haskell.nix`, an optional configured package
module, the treefmt/pre-commit/Redpanda modules, and the optional unmanaged `flake.module.nix`
before `use flake`. This prevents nix-direnv from retaining an obsolete dev
shell or pre-commit wrapper after an imported module changes.

When pre-commit support is enabled, the generated hook configuration also installs a
`commit-msg` hook that rejects literal `\n` escape sequences. This catches commit commands
that pass an escaped multi-line body to `git commit -m` instead of supplying real line
breaks. The existing treefmt hook continues to run at the ordinary `pre-commit` stage.

## Explicit retained-runtime development

Version 0.32.0 adds an opt-in shared scope. Null `haskellProject.runtime` preserves bare
shells, including compatibility with older toolchains lacking the new shell APIs.
An explicit runtime record contains `runtimeSelection` (name, generation, channel,
configuration) and every `applicationSelections` entry. No moving default fills missing
selections. The checked `applicationScope` supplies both primary shell and production
recipes; `packageSetIdentity` exposes its diagnostic identities. A secondary compiler
remains bare.

Declare custom application recipes in `ownPackages` and `applicationOverlays`; root and
CLI scaffolds declare theirs. Shared recipe overrides, undeclared packages and a second
compiler fail. Native tools go in `extraDevPackages`, headers/libraries in
`extraBuildInputs`, compatible inheritance in `inputsFrom`, and the project hook in
`shellHook`. Nullable `withHls` follows actual availability in runtime mode; unsupported
explicit requests fail. `packageSource` optionally supplies an audited root source
boundary; its default includes the complete flake source and all resources.

The module uses the toolchain's direct Nixpkgs import by default in runtime mode.
Explicit caller package-set definitions keep higher priority and remain subject to the
retained native-input guard. This avoids a `legacyPackages` library-version label mismatch
without relaxing compiler or native-library identity checks.

Published input pins: channel `61204acee837ca1237aef048367e12feb53c4009`, toolchain
`21933607e80ec4660a28a125a6f4c0707e358caf`, Nixpkgs
`d5dfd8e6716dde34398bc14bc87c10dece9c8c68`.
The expanded catalog in `mori://shinzui/haskell-nix` requires explicit
`applicationSelections` entries `heni = 1`, `hinagata = 1`, `shoko = 1` and
`typesafe-hs = 1`, including for consumers retaining an older runtime generation.
Preserve their existing runtime generation and other complementary selections.
Adopting runtime generation 6 separately requires `kioku = 9` and matching Cabal
imports; the module update does not select it automatically. The target manifest in
[upgrade-haskell-runtime](../../../blueprints/upgrade-haskell-runtime/README.md) records
the qualified Apple Silicon generation-2 configuration. Runtime consistency alone is
not a changed-code compilation speedup. Existing full SDK and separately accepted
executable recipes stay application-owned.

Use that blueprint for existing projects. Preserve their explicit selections, custom
inputs, cache trust, native tools, HLS, hooks, services and authored files. Recorded
updates require preview and shared-owner-aware three-way merges. Legacy adoption uses
`agent run --no-baseline` and invents no old version. The independent checker must pass
with `--native`; agent attendance does not establish acceptance.

## Service container images

Version 0.37.0 replaces the commented dockerTools image example with
`inputs.nix2container.packages.${system}.nix2container.buildImage`. The always-locked
builder pins upstream v1.1.0 at `e503eb81630a0c5d7ec244e08e0733650235d8f1` and follows the
application's nixpkgs. Existing Haskell toolchain and runtime pins remain unchanged.
Image definitions stay in unmanaged `flake.module.nix`: copy the example and uncomment
its Linux-only packages block for a service, keeping the actual executable name. Library
scaffolds do not acquire an image output. The example root includes runtime tools and TLS
roots through `pkgs.buildEnv`; add other assets and libraries required by the service.

On Linux:

```bash
nix build .#dockerImage
nix run .#dockerImage.copyToDockerDaemon
nix run .#dockerImage.copyTo -- docker-archive:/absolute/artifacts/service.tar:service:latest
```

The build result is an image description, so `docker load < result` no longer works.
`nix run .#dockerImage.copyToRegistry` pushes the configured name/tag when requested.
macOS evaluation omits the image; build Linux outputs in Linux CI or with a matching Linux
builder. The builder API and transport implementation are owned by
`mori://nlewo/nix2container` (artifact-level URI pending for `README.md` and `default.nix`).

Existing consumers use [upgrade-haskell-nix2container](../../../blueprints/upgrade-haskell-nix2container).
It preserves custom image configuration, root files, custom inputs and Seihou ownership,
translates dockerTools-only root commands, and updates archive consumers in CI/scripts.
A normal module update refreshes managed inputs and the example; it cannot rewrite an
existing unmanaged image automatically. Back up and inventory before updating. The blueprint
includes a 0.36.0 → 0.37.0 edge and a run workflow for earlier recorded consumers.

## The okf CLI

Version 0.39.0 adds `nix.okf`. When enabled, the dev shell gains the `okf` command from the
always-locked `okf` input, which the module pins to a released okf tag
(`mori://shinzui/okf/packages/okf-cli` 0.13.0.0 at `e0dd9e3047285caff6c4c4d9c6aee06e6ebb31b7`).
Every project on the same module version therefore validates its OKF bundles
(`okf validate docs/adr …`) with the same okf, locally and in CI's `nix develop`.

The input's `haskell-nix-dev`, `nix2container` and `redpanda-container` follow this flake, so
the CLI builds on the shared GHC and nixpkgs and is the same store path okf's own release
builds. Its `haskell-nix` is deliberately not followed: okf overrides that registry's
`baikai-src`, so it keeps its own node in the lock.

To move every project to a newer okf, release a new module version with
`update-nix-haskell-flake-lock.sh --okf-rev <full rev of the okf release tag>` and run
`seihou update nix-haskell-flake` in each project. Do not pin okf separately in
`flake.module.nix`; a project-local wrapper shadows the module's CLI on `PATH`.

## Reproducible locks

The point of this module is that every project it generates resolves to the **same** GHC,
HLS, cabal and nixpkgs — one store closure, one warm cache — while still letting each project
add inputs of its own.

### Pinned module inputs, shared toolchain follows

```nix
inputs = {
  haskell-nix-dev.url = "github:shinzui/haskell-nix-dev/<rev>";   # shared toolchain pin
  nixpkgs.follows          = "haskell-nix-dev/nixpkgs";
  flake-parts.follows      = "haskell-nix-dev/flake-parts";
  treefmt-nix.follows      = "haskell-nix-dev/treefmt-nix";       # (nix.treefmt)
  pre-commit-hooks.follows = "haskell-nix-dev/pre-commit-hooks";  # (nix.pre-commit)
  haskell-nix.url = "github:shinzui/haskell-nix/<rev>";
  redpanda-container.url = "github:shinzui/redpanda-container/<rev>";
  nix2container.url = "github:nlewo/nix2container/<rev>";
  nix2container.inputs.nixpkgs.follows = "nixpkgs";
  okf.url = "github:shinzui/okf/<released rev>";               # (nix.okf)
  okf.inputs.haskell-nix-dev.follows = "haskell-nix-dev";
};
```

Two properties fall out of this, and together they are the whole guarantee:

- **The rev is in `flake.nix`, not only in `flake.lock`.** A rev-pinned input is already
  fully resolved, so `nix flake update` — the command that updates *everything* — cannot move
  it. Run it in a generated project and `git diff flake.lock` comes back empty. A branch ref
  (`github:shinzui/haskell-nix-dev`) has the opposite behaviour: it is re-resolved to whatever
  `master` is that day, silently moving one project off the shared toolchain.
- **Toolchain inputs follow the base.** `nixpkgs`, flake-parts, treefmt-nix, and
  pre-commit-hooks read their revisions from the pinned base flake. The separately pinned
  `haskell-nix`, `redpanda-container`, `nix2container` and `okf` revisions move only with a module release.

The shipped `flake.lock` is therefore a **seed, not the source of truth**: it saves the first
`nix flake lock` a network round trip, and `nix flake lock` would reproduce it from `flake.nix`
alone. All module-owned inputs remain declared even when their feature is disabled, so every
feature combination reproduces the exact shipped lock. Disabled inputs are locked but are not
evaluated or built.

### `git add flake.lock` — immediately

Inside a git work tree, **Nix cannot see a `flake.lock` that git does not track.** A freshly
generated project whose lock is still untracked gets its inputs re-resolved from scratch on
the first `nix develop` or direnv load, which is exactly the "why did this project build its
own GHC?" failure. The generated `.envrc` checks for this and logs an error, but the fix is
simply to stage the lock with the rest of the scaffold:

```bash
git add flake.nix flake.lock nix/
```

### Adding inputs of your own

You can, and it costs you nothing: `nix flake lock` only *appends* nodes for inputs that are
missing, leaving every existing pin alone. Two rules keep it that way:

- **Pin your extra inputs by rev too** (`github:owner/repo/<rev>`). A rev-pinned extra is
  immune to everything below; a branch-ref extra can be re-resolved by a full update or by
  the recovery command in the next section.
- **Never run bare `nix flake update`.** It cannot touch the module-owned inputs, but it will
  bump every branch-ref input you added. Update yours by name: `nix flake update my-input`.

Note that adding an input means editing the managed `flake.nix`, which is a conflict at the
next `seihou run` (resolve with **accept new** and re-apply). Everything that does *not*
require a new input belongs in the unmanaged `flake.module.nix` instead.

### The shared `haskell-nix` patch registry

The most common extra input is already module-owned and always available as
`inputs.haskell-nix`; do not add it by hand. It is paired with this flake's
`haskell-nix-dev`:

```nix
haskell-nix = {
  url = "github:shinzui/haskell-nix/<rev>";    # pinned by the module
  inputs.haskell-nix-dev.follows = "haskell-nix-dev";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

`haskell-nix` builds its patches, checks, and GHC list on `haskell-nix-dev`'s nixpkgs, so the
two `follows` keep one `haskell-nix-dev` and one `nixpkgs` in the lock. Its revision is the
module's second pin: `update-nix-haskell-flake-lock.sh` moves it to the latest `haskell-nix`
together with `haskell-nix-dev`, and the shipped `flake.lock` carries its nodes. Like the
`haskell-nix-dev` pin it cannot be moved by `nix flake update`; projects take new shared
patches by moving to a newer module version. Consume it from `flake.module.nix` with
`inputs.haskell-nix.lib.haskellExtension` (see `flake.module.nix.example`), usually with
`nix.builtin-package = false`. The old `nix.haskell-nix` Boolean remains accepted only so
saved configurations upgrade cleanly; it no longer changes generated output.

### Moving the toolchain

The pinned rev ships in the module template, so the module version **is** the toolchain
generation. Move a project by moving it to a newer module version:

```bash
seihou update nix-haskell-flake     # or: seihou run nix-haskell-flake --with-migrations
git add flake.nix flake.lock && nix develop
```

Do not edit the rev in the generated `flake.nix`: it will be overwritten at the next run, and
in the meantime that project is alone on its toolchain. If a project genuinely needs a
different base-flake rev, override it in the lock instead, which leaves the managed file
untouched:

```bash
nix flake lock --override-input haskell-nix-dev github:shinzui/haskell-nix-dev/<rev>
```

### Recovering a drifted project

If a project's lock has already wandered off (someone ran `nix flake update`, or it was
generated before this module rev-pinned its inputs), snap the module-owned inputs back to the
canonical pins without disturbing your own:

```bash
nix flake lock \
  --reference-lock-file ~/.config/seihou/installed/nix-haskell-flake/files/flake.lock \
  --output-lock-file flake.lock
```

Inputs present in the reference take its pins; anything else is re-resolved — which is why
extra inputs should carry their own rev. Check the result with
`nix flake metadata --json | jq '.locks.nodes["haskell-nix-dev"].locked.rev'`.

## Extending your project (without migration conflicts)

`flake.nix` and everything under `nix/` are **seihou-managed**: they are regenerated by
`seihou run` and by module migrations. Editing them means accepting a conflict the next time
this module upgrades.

Dependent Seihou modules that need package-specific build outputs bind `nix.package-module` to
a project-relative `.nix` file they own, such as `nix/haskell-cli-app.nix`. The generated flake
imports that managed module after `nix/haskell.nix`. This is the compositional seam for scaffold
logic; it deliberately does not generate or claim `flake.module.nix`.

To customize **without conflicts**, copy the example to an unmanaged module:

```bash
cp flake.module.nix.example flake.module.nix
```

`flake.nix` imports it automatically when present:

```nix
imports = [ ./nix/haskell.nix … ]
  ++ nixpkgs.lib.optional (builtins.pathExists ./flake.module.nix) ./flake.module.nix;
```

seihou **never generates, touches, or migrates** `flake.module.nix`, so anything you put there
survives template upgrades untouched. It is an ordinary flake-parts module. Common extensions:

- **Dev-shell tools** (conflict-free, via the option declared in `nix/haskell.nix`):
  ```nix
  perSystem.haskellProject.extraDevPackages = [ pkgs.ghciwatch pkgs.haskellPackages.hpack ];
  ```
- **Extra outputs** — `perSystem.packages.*`, `perSystem.apps.*`, `perSystem.checks.*`, or an
  extra named `perSystem.devShells.<name>`.
- **Project-specific environment variables** (conflict-free) — the generated `.envrc` ends with
  `source_env_if_exists .envrc.local`, sourced *after* `eval "$shellHook"`, so put your own
  `export`s in an unmanaged, gitignored `.envrc.local`:
  ```bash
  # .envrc.local — never regenerated by seihou; direnv/bash syntax, not dotenv
  export HASKELL_ENV=development
  export MY_DB_URL="${PG_CONNECTION_STRING}"   # can read anything the shellHook exported
  ```
  Both `.envrc` and `.envrc.local` are gitignored (per-developer, not committed), and `.envrc`
  watches `.envrc.local` so creating or editing it reloads direnv. This is the conflict-free home
  for env exports — do **not** edit the managed `.envrc`.

**The one exception:** adding a brand-new flake **input** must be done in `flake.nix`'s
top-level `inputs` (a Nix requirement — inputs cannot be declared from an imported module).
That single edit will conflict on the next migration; resolve it with **accept new** and re-add
your input line. Everything else stays clean.

## Variables

| Name | Type | Default | Required | Validation | Description |
|------|------|---------|----------|------------|-------------|
| `project.name` | `text` | — | yes | `[a-z][a-z0-9-]*` | Project name (used in flake description and database name) |
| `project.description` | `text` | — | yes | — | One-line project description |
| `ghc.version` | `text` | `ghc9124` | yes | `ghc[0-9]+` | Default/primary GHC for the project's `nix develop` shell. Must be a GHC attribute the `haskell-nix-dev` base flake supports (currently `ghc9124` = GHC 9.12.4). Exported for dependent modules. |
| `ghc.secondary` | `text` | — | no | — | Optional second GHC attribute exposed as `nix develop .#<attr>` for cross-version testing. Must also be base-flake-supported. Leave unset for a single-version project. (Exactly one extra version is supported.) |
| `nix.process-compose` | `bool` | — | yes | — | Include process-compose in the dev shell and generate `process-compose.yaml` |
| `nix.postgresql` | `bool` | — | yes | — | Include postgresql (and `jq`) in the dev shell with local DB setup in the shellHook |
| `nix.redis` | `bool` | `false` | yes | — | Include `redis-server` and `redis-cli` in the dev shell. The shellHook exports `REDIS_SOCKET` and `REDIS_LOG` beneath the project-local `redis/` directory; when `nix.process-compose` is on, `process-compose.yaml` gains a socket-only `redis` process with TCP disabled. |
| `nix.clickhouse` | `bool` | `false` | yes | — | Include `clickhouse` in the dev shell with a local, rootless server. The shellHook exports `CLICKHOUSE_HOME` (per-project data dir) and `CLICKHOUSE_TCP_PORT`/`CLICKHOUSE_HTTP_PORT`; when `nix.process-compose` is on, `process-compose.yaml` gains a `clickhouse` process running `clickhouse-server` with a `SELECT 1` readiness probe. Uses clickhouse's embedded default config; override the ports if two projects clash. |
| `nix.okf` | `bool` | `false` | yes | — | Add the module-pinned `okf` CLI to the dev shell for the project's OKF documentation bundles. The always-locked `okf` input follows this flake's toolchain; when disabled it stays locked but is never built. See [The okf CLI](#the-okf-cli). |
| `nix.haskell-nix` | `bool` | `false` | no | — | Deprecated compatibility input; `inputs.haskell-nix` is always locked and available, so this value no longer changes output. |
| `nix.treefmt` | `bool` | `true` | yes | — | Generate/import `nix/treefmt.nix`. The input stays locked when disabled but is not evaluated or built. |
| `nix.pre-commit` | `bool` | `true` | yes | — | Generate/import `nix/pre-commit.nix`. The input stays locked when disabled but is not evaluated or built. |
| `nix.package-module` | `text` | — | no | `[A-Za-z0-9][A-Za-z0-9_/-]*[.]nix` | Project-relative managed flake-parts module supplied by a dependent scaffold. Leave unset for the built-in root package or unmanaged custom wiring. |
| `nix.fourmolu-ghc-opts` | `text` | — | no | — | Optional override for fourmolu's GHC options (the language extensions it must be told about, since it can't auto-detect "manual" ones). Leave unset to use treefmt-nix's defaults (`BangPatterns`, `PatternSynonyms`, `TypeApplications`). Set it when those don't fit — e.g. a project that uses `pattern` as an identifier (lens-generated fields) must drop `PatternSynonyms`, or one using CPP must add it. Value is the space-separated, double-quoted, bare extension names spliced into a Nix list, e.g. `"BangPatterns" "TypeApplications" "CPP"` (no `-X` prefix; treefmt-nix adds it). Only used when `nix.treefmt` is enabled. |

## Prompts

The following values are asked interactively (unless supplied via `--var`):

- **`project.name`** — What is your project name?
- **`project.description`** — Describe your project in one line:
- **`ghc.version`** — Which GHC version? (must be supported by the haskell-nix-dev base flake)
  - Choices: `ghc9124`
- **`nix.process-compose`** — Include process-compose for service orchestration?
- **`nix.postgresql`** — Include PostgreSQL with local database setup?
- **`nix.redis`** — Include Redis with a local socket-only server?
- **`nix.clickhouse`** — Include ClickHouse with a local server?
- **`nix.okf`** — Include the okf CLI for OKF documentation bundles?
- **`nix.treefmt`** — Include treefmt-nix for code formatting (fourmolu, nixpkgs-fmt, cabal-gild)?
- **`nix.pre-commit`** — Include pre-commit hooks via git-hooks.nix?

`ghc.secondary`, `nix.package-module`, and the deprecated `nix.haskell-nix` input have no
prompts. Supply `ghc.secondary` or `nix.package-module` through a dependency binding or `--var`
when needed. Likewise `nix.fourmolu-ghc-opts` has no prompt — supply it with
`--var nix.fourmolu-ghc-opts='"BangPatterns" "TypeApplications" "CPP"'` when the default
fourmolu extensions don't suit the project.

## Exports

Variables this module exposes to parent modules:

- `project.name`
- `ghc.version`

## Generated Files

When run, this module writes:

- `flake.nix` — strategy: `template` (flake-parts stub)
- `nix/haskell.nix` — strategy: `template` (devShells via `mkDevShell`, package via `callCabal2nix`)
- `nix/treefmt.nix` — strategy: `template`
  - Applied when: `Eq nix.treefmt true`
- `nix/pre-commit.nix` — strategy: `template`
  - Applied when: `Eq nix.pre-commit true`
- `flake.module.nix.example` — strategy: `template` (copy to `flake.module.nix` to customize)
- `flake.lock` — strategy: `copy`; the exact canonical lock. Every module-owned input remains
  declared so feature toggles reproduce it byte-for-byte. Derivable from `flake.nix` — see
  [Reproducible locks](#reproducible-locks)
- `process-compose.yaml` — strategy: `template`
  - Applied when: `Eq nix.process-compose true`
  - Emits a `postgres` (+ `create_schema`) process when `nix.postgresql`, a socket-only `redis`
    process when `nix.redis`, and a `clickhouse` process when `nix.clickhouse`
- `.envrc` — strategy: `template`; watches every local module imported by
  `flake.nix` (plus `.envrc.local`) before loading the dev shell, errors if `flake.lock` is
  untracked (Nix ignores an untracked lock and would re-resolve every input), and ends with
  `source_env_if_exists .envrc.local` so project-specific `export`s live in an unmanaged,
  gitignored `.envrc.local` instead of the managed `.envrc`
- `fourmolu.yaml` — strategy: `copy`; the single shared formatter configuration owned by this
  environment module; preserves explicit import groups so generated local imports do not move
  based on the namespace's alphabetical position
- `.gitignore` — strategy: `template`, patch `append-line-if-absent`
  - Appends `.envrc`, `.envrc.local`, Haskell build artifacts (`dist`, `dist-*`, `cabal-dev`,
    `.direnv`, `cabal.project.local`, and `/result` and `/result-*`, anchored to the root with `!result` and `!result-*` undoing the unanchored rules of earlier versions), (when `nix.pre-commit`)
    `.pre-commit-config.yaml`, (when `nix.redis`) `redis/`, and (when `nix.clickhouse`)
    `clickhouse/`

## Redis socket interface

With `nix.redis=true`, entering the generated development shell creates the local `redis/`
directory and exports:

```bash
REDIS_SOCKET="$PWD/redis/redis.sock"
REDIS_LOG="$PWD/redis/redis.log"
```

When `nix.process-compose=true` as well, the generated `redis` process starts Redis in the
foreground with TCP port `0`, owner-only UNIX-socket permissions, and snapshot persistence
disabled. Applications and health checks connect through `REDIS_SOCKET`; no TCP host or port
is exported. UNIX-domain socket paths have platform limits; Redis 8.8.0 on macOS requires the
full path to be under 104 bytes, so use a shorter checkout path if `redis/redis.log` reports
that the socket path is too long.

## Migrations

| From | To | Effect |
|------|----|--------|
| `0.41.0` | `0.42.0` | Pins the shared `mori://shinzui/haskell-nix` channel at `61204acee837ca1237aef048367e12feb53c4009`, adding retained runtime generation 12 (`keiro-runtime-12`): generation 11 with warp 3.4.22, http2 5.4.14, http-semantics 0.4.2, time-manager 0.5.2, network 3.2.16.0 and recv 0.1.3, which carry warp 3.4.19's security fixes. The channel is additive: earlier generations, profiles and named selections keep their identities, so consumers that stay on generation 11 or earlier only regenerate. The toolchain and Nixpkgs pins stay fixed. Adopting generation 12 is an explicit selection with matching Cabal imports. Apply the managed files with `seihou update nix-haskell-flake`. |
| `0.40.1` | `0.41.0` | Pins the shared `mori://shinzui/haskell-nix` channel at `d6195ae3bb0f89ec26163dc2eba5ce9ffebb162e`, making Keiro 0.26.0.0 available through retained runtime generations 10 and 11. The toolchain and Nixpkgs pins stay fixed. Consumers select their runtime generation and matching Cabal imports explicitly. Apply the managed files with `seihou update nix-haskell-flake`. |
| `0.40.0` | `0.40.1` | Generates `nix/haskell.nix` in the configured Nix formatter's layout so treefmt preserves the Seihou baseline. After `seihou update nix-haskell-flake`, remove any project-local formatter exclusion added for this file. |
| `0.39.0` | `0.40.0` | Moves the rev-pinned `redpanda-container` input from `c2ccecf` to `2107c2856a19e586a8c65d0280bb54f221678b6f` and makes generated `nix/redpanda.nix` set `package = null`, so `redpanda-local-*` run the host's `container` CLI from PATH instead of this flake's nixpkgs `container` (1.1.0), which did not match a 1.5.0 apiserver and made `redpanda-local-up` hang on `container start`. The scripts now refuse a CLI/server version mismatch up front and bound `container start`/`network create` with a diagnosis. Toolchain, nixpkgs, `haskell-nix`, `nix2container` and `okf` pins stay fixed. No migration operations; regenerate managed files through Seihou. |
| `0.38.0` | `0.39.0` | Adds the always-locked, rev-pinned `okf` input (okf-cli 0.13.0.0, `e0dd9e3047285caff6c4c4d9c6aee06e6ebb31b7`) and the optional `nix.okf` toggle that puts its CLI in the dev shell. Its `haskell-nix-dev`, `nix2container` and `redpanda-container` follow this flake; its own `haskell-nix` node stays separate because okf overrides `baikai-src`. Toolchain, nixpkgs and `haskell-nix` pins stay fixed. No migration operations; regenerate managed files through Seihou. Projects that pinned okf in `flake.module.nix` can delete that wrapper and enable `nix.okf`. |
| `0.35.0` | `0.36.0` | Moves the shared `mori://shinzui/haskell-nix` channel pin to `dedd4d81589e99d97137eb36f88423c70c7d69f5`, making retained runtime generation 6 available with the latest release cohort and inspection packages. Toolchain and Nixpkgs pins stay fixed. Existing explicit runtime and complementary selections are preserved; adopting generation 6 requires an explicit selection with `kioku = 9` and the matching Cabal imports. No migration operations; regenerate managed files through Seihou. |
| `0.36.0` | `0.37.0` | Pins nix2container v1.1.0 with application nixpkgs follows and replaces the Linux-only service image example. Build results are image descriptions; use copy helpers for Docker, registries or explicit archive export. Existing unmanaged images require the upgrade-haskell-nix2container blueprint. Haskell toolchain/runtime pins stay fixed; no automatic migration operations. |
| `0.37.0` | `0.37.1` | Anchors the `nix build` ignore rules to the root, so source files named `result-*` stay tracked. An ordinary update fixes existing projects: the appended `!result` and `!result-*` override the old lines, which remain and are safe to delete. |
| `0.34.0` | `0.35.0` | Removes the obsolete `.envrc` ignore entry while preserving `.envrc.local`, so fresh clones retain the managed development environment. |
| `0.33.0` | `0.34.0` | Moves only the shared `mori://shinzui/haskell-nix` registry pin to `d13245db8a3e2c1c559185c0adf87285259b7ab2`, adding immutable Kiroku generation 4 with Store 0.11.0.1 and migrations 0.7.1.0. Consumers can select Keiro generation 7, Kiroku 4, and Shibuya 3 together. Existing explicit family selections stay unchanged; toolchain and nixpkgs pins stay fixed. Regenerate managed files through Seihou. |
| `0.30.0` | `0.31.0` | Moves the shared `mori://shinzui/haskell-nix` channel to `58a2c26c5be7cdf222fba6323939a67d3c62f193`, supplying the generated 462-package cohort, current Kioku/Shikumi patches and coherent CLI/WAI dependencies. Toolchain and nixpkgs pins remain fixed. Regenerate managed files; remove consumer Hackage replacements only after composing the shared extension and passing application checks. Linux and fresh-CI cache acceptance remain pending in the channel. |
| `0.28.0` | `0.30.0` | Moves only the shared `mori://shinzui/haskell-nix` registry pin to `5cb50cab752945d1a0278c9347edaa5918f6d158`, selecting released Keiro 0.21.0.0 and Kioku 0.9.0.1 while retaining the Shibuya PGMQ adapter 0.16.1.0 correction. Supersedes the unpublished 0.29.0 preparation. Toolchain and nixpkgs pins remain unchanged; regeneration is sufficient. |
| `0.27.0` | `0.28.0` | Moves only the shared `haskell-nix` registry pin to `4cf6b38`, selecting released Keiro 0.20.0.0, Kioku 0.9.0.0 and Kiroku Store 0.11.0.0. Toolchain and nixpkgs pins remain unchanged. No migration operations; regeneration is sufficient. |
| `0.26.0` | `0.27.0` | Moves only the shared `haskell-nix` registry pin from `018d1e3` to `833edbe`, publishing the Keiro generation-3 family plus refreshed `baikai` and `shikumi` channels. The `haskell-nix-dev` and nixpkgs pins remain unchanged, so this is not a toolchain rebuild. No migration operations; regeneration is sufficient. |
| `0.25.0` | `0.26.0` | Moves only the shared `haskell-nix` registry pin from `7b696dc` to `018d1e3`, publishing the coherent Keiro 0.18 GitHub/Hackage channels. The `haskell-nix-dev` and nixpkgs pins remain unchanged, so this is not a toolchain rebuild. No migration operations; regeneration is sufficient. |
| `0.24.0` | `0.25.0` | Adds optional `nix.package-module` managed imports, makes all module-owned inputs unconditional so every feature combination preserves the exact canonical lock, and preserves explicit Fourmolu import groups so generated local imports remain stable for every namespace. `nix.haskell-nix` becomes a deprecated no-op compatibility input. No migration operations; regeneration is sufficient. |
| `0.19.0` | `0.20.0` | `.envrc` ends with `source_env_if_exists .envrc.local` (and watches it); `.gitignore` also ignores `.envrc.local`. Project-specific `export`s move out of the managed `.envrc` into an unmanaged `.envrc.local`. No migration ops — regenerating `.envrc`/`.gitignore` is enough. |
| `0.10.0` | `0.11.0` | Retire the top-level `treefmt.nix` (its config moved into `nix/treefmt.nix`). |
| `0.15.0` | `0.16.0` | `nix/treefmt.nix` switches the `.cabal` formatter from `cabal-fmt` to [`cabal-gild`](https://github.com/tfausak/cabal-gild). No migration ops — regenerating the file is enough. |
| `0.18.0` | `0.19.0` | Pins `haskell-nix` by rev in the template (latest, `7b696dc`) and ships it in the canonical lock; drops the `nix.haskell-nix-rev` var. No migration ops. |
| `0.17.0` | `0.18.0` | Moves the pin to `haskell-nix-dev` `206ecd2` (nixpkgs `d5dfd8e`, 26.11; `x86_64-darwin` dropped). New `nix.haskell-nix` / `nix.haskell-nix-rev` vars make the `haskell-nix` input module-owned and paired with `haskell-nix-dev`. No migration ops; see below. |
| `0.16.0` | `0.17.0` | `flake.nix` pins `haskell-nix-dev` by rev and `follows` it for `flake-parts` and `pre-commit-hooks` (previously their own branch-ref `url`s). `.envrc` gains an untracked-`flake.lock` guard. No migration ops — regenerating both files is enough. |

The `0.16.0` formatter swap needs no `seihou migrate` step: `seihou run nix-haskell-flake --force`
regenerates `nix/treefmt.nix` with `programs.cabal-gild.enable`. Expect a one-time reformat of every
`.cabal` file on the next `nix fmt` — cabal-gild's output differs from cabal-fmt's, and it also
formats `cabal.project` and `cabal.project.local`, which cabal-fmt left alone. Commit that reformat
on its own so it does not muddy later diffs.

The `0.19.0` release needs no `seihou migrate` step: `seihou update nix-haskell-flake`
regenerates `flake.nix` with the pinned `haskell-nix` URL. Drop any saved
`nix.haskell-nix-rev` value; the module now decides the revision.

The `0.18.0` release needs no `seihou migrate` step. It moves nixpkgs (June → September 2026),
so the first build after `seihou update nix-haskell-flake` recompiles the project's Haskell
closure; GHC and cabal come from cache.nixos.org and HLS from the shinzui Cachix once the
`haskell-nix-dev` CI run completes. Projects that added `haskell-nix` to
`flake.nix` by hand should move it to the module: rerun with `--var nix.haskell-nix=true`
accept the new
`flake.nix`, drop the hand-written `haskell-nix` lines, and re-lock. Projects that leave
`nix.haskell-nix` off regenerate an identical `flake.nix`.

The `0.25.0` update needs no file move or deletion. `seihou update nix-haskell-flake`
regenerates `flake.nix`, `.envrc`, and the canonical lock. What to expect per project:

- **Every feature combination** gets the canonical lock verbatim. Inputs for disabled features
  remain locked but are not evaluated or built, and `nix flake lock` leaves the file unchanged.
- **Dependent scaffolds** may bind `nix.package-module`; direct users normally leave it unset.
- **Existing `nix.haskell-nix` settings** may remain in saved configuration but no longer change
  output because the registry input is always available.
- **Projects with inputs of their own** in `flake.nix`: the regenerated stub drops them, so
  re-add them (rev-pinned) after the update and re-lock. See
  [Adding inputs of your own](#adding-inputs-of-your-own).

The `0.27.0` update changes only the always-locked shared `haskell-nix` registry revision,
moving it from `018d1e3` to `833edbe`. It publishes the Keiro generation-3 family plus refreshed
`baikai` and `shikumi` channels while retaining `haskell-nix-dev` `206ecd2` and nixpkgs `d5dfd8e`.
Projects need only run `seihou update nix-haskell-flake`; no migration or toolchain rebuild is
introduced by this module release.

The `0.26.0` update changed only the always-locked shared `haskell-nix` registry revision. It
published the Keiro 0.18 family while retaining `haskell-nix-dev` `206ecd2` and nixpkgs `d5dfd8e`.
Projects need only run `seihou update nix-haskell-flake`; no migration or toolchain rebuild is
introduced by that module release.

Afterwards, verify the guarantee holds — this should print no diff:

```bash
nix flake update && git diff --exit-code flake.lock && echo "pins are immovable"
```

The `0.11.0` rewrite restructures the flake into flake-parts modules. The new `flake.nix` and
`nix/*.nix` files are (re)generated by `seihou run`; the migration only removes the orphaned
top-level `treefmt.nix` (a no-op for projects that never enabled treefmt).

```bash
seihou migrate nix-haskell-flake --dry-run   # preview
seihou migrate nix-haskell-flake             # apply, then regenerate with `seihou run`
# or, to do both in one step:
seihou run nix-haskell-flake --with-migrations
```

**Note on existing customized projects:** `flake.nix` and `nix/*.nix` are regenerated, so any
hand edits to those files become conflicts (resolve with **accept new** and move customizations
into `flake.module.nix`, or **keep current** to stay on the old structure). This is a one-time
cost; afterward, customizations living in `flake.module.nix` migrate without conflict. The
migration refuses to delete a hand-edited `treefmt.nix` without `--force`.

## Maintaining the pin (module maintainers)

`files/flake.nix.tpl` and `files/flake.lock` must move together — the lock is the render of
the template's pin, and a mismatch would hand new projects a lock that Nix immediately
rewrites. `scripts/update-nix-haskell-flake-lock.sh` in this repo is the only supported way to
move them:

```bash
./scripts/update-nix-haskell-flake-lock.sh              # bump haskell-nix-dev and haskell-nix to latest master
./scripts/update-nix-haskell-flake-lock.sh --rev <rev>  # or pin a specific haskell-nix-dev rev
./scripts/update-nix-haskell-flake-lock.sh --haskell-nix-rev <rev>  # …or haskell-nix rev
./scripts/update-nix-haskell-flake-lock.sh --nix2container-rev <rev> # explicitly move the released image builder
./scripts/update-nix-haskell-flake-lock.sh --okf-rev <rev>           # move the okf CLI to a released tag's rev
./scripts/update-nix-haskell-flake-lock.sh --check      # CI: is the shipped pair current?
```

It rewrites the selected revisions in the template, preserving the released nix2container
and okf pins unless explicitly overridden, renders the canonical inputs graph, locks it, and only
then writes both files — after asserting two things that the whole
guarantee rests on:

1. `nix flake update` against the freshly generated lock is a **no-op**, i.e. every
   module-owned input really is decided by the immutable selections.
2. A minimal feature configuration reproduces the **exact same lock**, proving that feature
   toggles cannot add or prune module-owned nodes.

The script does not bump the module version or commit. After running it: bump `version` in
`module.dhall` and in `seihou-registry.dhall`, add a row to the Migrations table above saying
what moved (and whether `nixpkgs` moved, since that is what decides a toolchain rebuild), then
commit both files together.

To bump `flake-parts` or `pre-commit-hooks` rather than the toolchain, update them in the
`haskell-nix-dev` repo first — it owns those pins now — and then run this script against the
resulting rev.

## Removal

This module is **not removable** — `seihou remove nix-haskell-flake` will refuse. File
additions made by this module will have to be reverted manually.

## Usage

Apply the module:

```bash
seihou run nix-haskell-flake
```

With variable overrides:

```bash
seihou run nix-haskell-flake --var project.name=my-app --var nix.postgresql=true
```

Enable the project-local, socket-only Redis server:

```bash
seihou run nix-haskell-flake \
  --var project.name=my-app \
  --var nix.process-compose=true \
  --var nix.postgresql=false \
  --var nix.redis=true
```

Preview without writing files:

```bash
seihou run nix-haskell-flake --dry-run
```

## See Also

- `module.dhall` — full module definition and authoritative source
- `files/` — template sources (`flake.nix.tpl`, `nix/*.tpl`, `flake.module.nix.example.tpl`, …)

## Predictable ignore-line cleanup

Version 0.38.0 declares the 0.34.0-to-0.35.0 `.envrc` cleanup with `RemoveLine`.
It requires Seihou CLI v0.16.0.0 or later. Upgrade the
CLI first, then run `seihou update nix-haskell-flake --include-shared-owners`.
The normal preview shows the exact removal; no `.gitignore` pre-edit or separate
migration command is needed. `.envrc.local`, unrelated rules and user edits are
preserved. Missing files or absent matches are no-ops. Old immutable module
versions still carry the opaque shell migration.
