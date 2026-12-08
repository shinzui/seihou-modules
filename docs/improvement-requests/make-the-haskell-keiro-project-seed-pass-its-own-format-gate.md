---
type: Improvement Request
title: "Make the haskell-keiro-project seed pass its own format gate"
description: "Seed Cabal files, cabal.project and Haskell modules that the treefmt configuration installed by nix-haskell-flake leaves unchanged, and stop telling implementers to write leading-comma dependencies that cabal-gild rewrites, so the first commit of a fresh seed is not rejected by its own pre-commit hook."
generated:
  by: "claude-code/claude-opus-5-5"
  at: "2026-12-08T03:02:39Z"
timestamp: "2026-12-08T03:02:39Z"
requestId: IR-2
status: proposed
origin: mori://shinzui/shiori
acceptanceCriteria:
  - id: AC-1
    statement: "Applying haskell-keiro-project together with nix-haskell-flake (nix.treefmt=true, nix.pre-commit=true) to an empty repository yields a tree that the generated formatter leaves unchanged, so the first `git commit` passes the treefmt pre-commit hook."
    verification: "The bootstrap check renders the seed, runs `nix fmt` and asserts `git diff --exit-code` over every seeded file, as scripts/test-haskell-flake-formatting.py already does for nix/haskell.nix."
  - id: AC-2
    statement: "The seeded docs/bootstrap-keiro.md describes the dependency comma style the formatter produces instead of requiring leading-comma dependencies."
    verification: "Read the rendered docs/bootstrap-keiro.md and confirm it no longer instructs leading commas, and that scripts/check-keiro-bootstrap.py no longer asserts the leading-comma form."
---

# Improvement Request: Make the haskell-keiro-project seed pass its own format gate

## Status

- **Status:** proposed (2026-12-08)
- **Origin:** `mori://shinzui/shiori`, raised from the Shiori friction entry `mori://shinzui/shiori/okf/friction-log/concepts/FRIC-1`, met while bootstrapping Shiori on haskell-keiro-project 0.4.1 with nix-haskell-flake 0.42.0.
- **Owner of the build:** `shinzui/seihou-modules`

The observation is copied from the friction entry and was not re-run here.

## What happens

Shiori applied `seihou run haskell-keiro-project` (with `nix.okf=true`, `mori.generate=false`) and committed the fresh tree with `nix develop -c git commit`. The treefmt pre-commit hook runs with `--fail-on-change`. It reformatted 13 seeded files (the six `.cabal` files, `cabal.project`, and five Haskell modules) and aborted the commit:

```text
ERRO file has changed path=shiori-server/shiori-server.cabal ...
Error: unexpected changes detected, --fail-on-change is enabled
```

cabal-gild rewrote the seeded leading-comma `build-depends` into trailing commas.

## What exists today

Verified on 2026-12-08 against seihou-modules at `23a3af4`, where haskell-keiro-project is 0.4.1 and nix-haskell-flake is 0.42.0. The repository has no release tags, so the current module versions are the released ones.

- `modules/haskell/haskell-keiro-project/files/*.cabal.tpl` still write leading-comma `build-depends` (for example `server.cabal.tpl`: `base >=4.21 && <4.22` followed by `, {{project.name}}-core ==0.1.0.0`).
- `modules/haskell/nix-haskell-flake/files/nix/treefmt.nix.tpl` enables `programs.cabal-gild`, which emits trailing commas.
- `files/bootstrap.md.tpl` ("Complete the six package boundaries") tells implementers to use "hand-written Cabal files, leading-comma dependencies", which the formatter then undoes.
- `scripts/check-keiro-bootstrap.py` asserts on the leading-comma form (`f', {name}-' not in contents`) and never runs `nix fmt` over the rendered seed. `scripts/test-haskell-flake-formatting.py` checks the formatter baseline only for `nix/haskell.nix`.

## Minimal reproduction

1. Render haskell-keiro-project and nix-haskell-flake into an empty directory with `nix.treefmt=true` and `nix.pre-commit=true`.
2. `git add -A && nix develop -c git commit -m "chore: seed"`.
3. The hook reports `unexpected changes detected, --fail-on-change is enabled` and lists the `.cabal` files, `cabal.project` and the seeded Haskell modules.

## Requested change

Render the seed in the formatter's output form (or format it as the last apply step), extend the formatter baseline test to every seeded file, and align the bootstrap brief and its check with the comma style the formatter produces.

## Workaround

Run `nix fmt` once after applying the seed, accept its output (trailing commas), and commit the formatted tree.
