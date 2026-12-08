---
type: Improvement Request
title: "Stop the haskell-keiro-project seed doubling the generated module root"
description: "The seeded workspace manifest declares `module <Namespace>` and the shared member declares `context <project>`; keiro-dsl's collocated layout composes both, so generated modules land under <Namespace>.<Namespace>.*. Seed and document a manifest whose generated modules land at <Namespace>.<Aggregate>.Generated.*."
generated:
  by: "claude-code/claude-opus-5-5"
  at: "2026-12-08T03:02:39Z"
timestamp: "2026-12-08T03:02:39Z"
requestId: IR-3
status: proposed
origin: mori://shinzui/shiori
acceptanceCriteria:
  - id: AC-1
    statement: "A fresh haskell-keiro-project seed with one added aggregate member, scaffolded with the keiro-dsl release the seed targets, generates modules named <Namespace>.<Aggregate>.Generated.* and <Namespace>.Generated.Nominals, with no repeated namespace segment."
    verification: "The bootstrap check adds a minimal aggregate member to the rendered seed, runs `just keiro-scaffold`, and asserts no generated module name begins with `<Namespace>.<Namespace>.`."
  - id: AC-2
    statement: "The seeded docs/bootstrap-keiro.md no longer tells implementers to preserve a module clause that doubles the root, and scripts/check-keiro-bootstrap.py no longer asserts that clause."
    verification: "Read the rendered docs/bootstrap-keiro.md section \"Author one workspace before domain Haskell\" and the workspace assertions in scripts/check-keiro-bootstrap.py."
---

# Improvement Request: Stop the haskell-keiro-project seed doubling the generated module root

## Status

- **Status:** proposed (2026-12-08)
- **Origin:** `mori://shinzui/shiori`, raised from the Shiori friction entry `mori://shinzui/shiori/okf/friction-log/concepts/FRIC-2`, met while modelling Shiori's first aggregates on haskell-keiro-project 0.4.1 with keiro-dsl 0.27.0.0.
- **Owner of the build:** `shinzui/seihou-modules`

The observation is copied from the friction entry and was not re-run here. The composition rule was read in keiro-dsl's released documentation.

## What happens

Shiori scaffolded an experimental workspace shaped like the seed, with manifest `module Exp` and member `context exp`, using keiro-dsl 0.27.0.0. The generated modules were `Exp.Exp.Mark.Generated.Domain` and `Exp.Exp.Generated.Nominals`:

```text
module Exp.Exp.Mark.Generated.Domain where
```

Without the manifest `module` clause they are `Exp.Mark.Generated.Domain`, the layout Shiori's MasterPlan and the vertical-slice standard expect.

## What exists today

Verified on 2026-12-08 against seihou-modules at `23a3af4`, where haskell-keiro-project is 0.4.1. The repository has no release tags, so the current module version is the released one.

- `modules/haskell/haskell-keiro-project/files/workspace.tpl` writes `module {{project.namespace}}` and `layout collocated`; `files/shared.keiro.tpl` writes `context {{keiro.context}}` defaulting to `{{project.name}}`.
- `files/bootstrap.md.tpl` ("Author one workspace before domain Haskell") says: "Preserve the explicit `module {{project.namespace}}`, `layout collocated`, and `runtime-package {{project.name}}-core`."
- `scripts/check-keiro-bootstrap.py` asserts `f'module {namespace}\n' in workspace`, but never scaffolds an aggregate, so the doubled root is not observed.
- keiro-dsl 0.27.0.0 documents the collocated prefix as `<root>.<Ctx>.Generated.*` (`mori://shinzui/keiro`, `docs/user/keiro-dsl-workspaces-and-generated-code.md` at tag `keiro-dsl-0.27.0.0`; artifact-level URI pending), so a root equal to the context's module name is repeated.

## Minimal reproduction

1. Render haskell-keiro-project with `project.name=exp` (namespace `Exp`).
2. Add a member `domain/exp/mark.keiro` with one aggregate `Mark` in `context exp`, and register it with a `spec` clause in `domain/exp.keiro-workspace`.
3. Run `just keiro-scaffold`; the generated domain module is `Exp.Exp.Mark.Generated.Domain`.
4. Remove the `module Exp` line from the manifest and re-scaffold; it is `Exp.Mark.Generated.Domain`.

## Requested change

Seed a manifest (and, if needed, a context default) whose composed root is the project namespace once, update the bootstrap brief to match, and extend the bootstrap check to scaffold one aggregate and assert the generated module names.

## Workaround

Remove the `module` clause from the workspace manifest, as `mori://shinzui/jinmyaku/okf/adrs/concepts/ADR-3` did.
