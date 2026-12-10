---
type: SeihouBlueprint
title: upgrade-fumadocs
description: Upgrade existing Fumadocs sites to the shared Bun flake-parts modules
  while preserving custom content, package-manager workflows, fonts, CI gates, and
  Seihou ownership
resource: seihou://seihou-modules/blueprints/upgrade-fumadocs
tags:
- typescript
- fumadocs
- nix
- flake-parts
- migration
status: stable
generated:
  by: seihou-okf-extension/0.16.0.2
seihouMigrationEdges:
- anchor: migration-0_2e_1_2e_2-0_2e_2_2e_1
  from: 0.1.2
  to: 0.2.1
- anchor: migration-0_2e_2_2e_1-0_2e_3_2e_0
  from: 0.2.1
  to: 0.3.0
- anchor: migration-0_2e_3_2e_0-0_2e_6_2e_0
  from: 0.3.0
  to: 0.6.0
version: 0.3.1
---

# upgrade-fumadocs

Upgrade existing Fumadocs sites to the shared Bun flake-parts modules while preserving custom content, package-manager workflows, fonts, CI gates, and Seihou ownership

**Version:** 0.3.1

## When to use

Use this blueprint when you want an agent to carry out the task under Agent prompt.

## How to use

Run from the target project directory with an authenticated Seihou agent provider. Supply the declared variables and prompt answers. Review Base modules, Reference files and Tools before starting.

If the artifact is not installed, set `REGISTRY_GIT_URL` to the Git URL of its publishing registry and run:

```bash
seihou install "$REGISTRY_GIT_URL" --module upgrade-fumadocs
```

```bash
seihou agent run upgrade-fumadocs
```

Seihou applies the declared base modules, prepares the reference files and starts an agent session with the rendered task and tool permissions.

## Declaration metadata

- description: `Upgrade an existing Fumadocs site to the current fumadocs and nix-bun-flake modules, preserving content, custom components, package-manager workflows, fonts, CI gates, and Seihou ownership; validates the production static site and never commits`
- tags: `typescript`, `fumadocs`, `nix`, `flake-parts`, `migration`, `docs`

## Base modules

This blueprint declares no base modules.

## Agent prompt

```text
# Upgrade this Fumadocs site and adopt the shared flake-parts modules

Upgrade the existing project in place to the tested Fumadocs cohort in target-versions.json
and the latest published nix-bun-flake release.
The canonical scaffold belongs to mori://shinzui/seihou-modules/templates/fumadocs
and mori://shinzui/seihou-modules/templates/nix-bun-flake. Read the
current installed/source module definitions and templates before changing files.
Do not use the blueprint references as an independent replacement scaffold.

## Inventory and preservation

Read project instructions, git status, package.json, its lock, CI, justfile, flake.nix,
.envrc, tsconfig, lint/format configuration, content configuration, and the Seihou manifest.
Back up modified managed files and the manifest outside the project. Record the initial
content hashes. Preserve unrelated dirty files, documentation, navigation, custom routes,
MDX registrations, SVG/interactive diagrams, syntax grammars, highlighting, font fallback,
existing ports, package-manager choice, and every quality gate. Never replace the content
with the template's starter pages. Do not introduce personal paths or licensed font files.
Do not commit or push unless the user explicitly authorizes it.

baseModules is deliberately empty: applying a fresh baseline before inspecting a legacy
site would overwrite its package/configuration files and documentation entry page.

## Canonical environment and ownership

Refresh or discover the current module copies. Install from the registered remote for normal
use. For an unpublished checkout test, use an isolated external candidate cache seeded
from the registered remote and overlaid with the reviewed module checkout. Retain remote
origin metadata and document that publication is pending.

nix-bun-flake always targets its latest published release, never a recorded version.
After refreshing the installed copies, run seihou outdated --json and require its nix-bun-flake
entry to have "status": "up to date". Record that version in the migration report. Bun, TypeScript,
oxlint, oxfmt and just come from that release's nix/tooling.nix,
nix/tooling-sources.json and flake.lock. Take their versions from there; do not pin them in
package.json or anywhere else. Project-local copies record
project origins, which require committing those definitions; repair-origins only repairs
machine-local remote URLs and cannot convert a project origin. Do not hand-edit identities.
Generate a fresh composed scaffold in a temporary project using those exact module copies
and the existing project variables. Set docs.starter-content=false for adoption. This gives the canonical lock and hashes without
modifying the real project. Keep hooks at their existing setting; if enabled, preserve all
custom hooks in an unmanaged extension and ignore generated route/collection files.

Move extra tools into flake.module.nix via perSystem.bunProject.extraDevPackages.
A pnpm project can retain Node and pnpm there; adopting the Bun module does not require
changing the package manager. Move environment exports to ignored .envrc.local and retain
portable font handling. The managed environment is flake.nix, flake.lock, nix/bun.nix,
nix/tooling.nix, nix/tooling-sources.json, optional nix/pre-commit.nix, and .envrc.
Keep every revision-pinned module input and the follows graph from the current module.
Keep custom inputs pinned separately; additional inputs append lock nodes.

Use seihou update for a recorded application. Preview first. If an older Bun-only application
owns the shared files, update it after preserving its customizations, then adopt the composed
Fumadocs application with seihou run fumadocs using explicit project/docs variables. Use
--force only after preserving and reviewing each collision, then merge back customizations
from the backup. Do not remove an application blindly: removing it deletes its managed files.
Pass --json when applying a reviewed update noninteractively: without it an unattended
confirmation can cancel with exit status zero. Use Seihou's own operations to establish application IDs, module instances and baselines;
never fabricate hashes or application identifiers. If a reviewed manifest repair is necessary,
back it up and preserve canonical generated baselines, origins, and all unrelated records.
Document that consumer-owned edits to managed Fumadocs app files remain modifications; do
not disguise them as generated content. Use supported manifest repair-origins for local URLs.

## Package and source upgrade

Merge target dependency changes into the existing manifest, retaining custom scripts and
packages. Remove the obsolete @orama/orama dependency only if no custom feature still uses
it. Highlight code with @pierre/highlights through createHighlights() and
rehypeCodeFromHighlighter, as the current module's source.config.ts does, instead of
Shiki's rehypeCodeOptions; with OpenAPI, use createOpenAPIPageBase and declare shiki directly. Use useStaticSearch({ locale }) from fumadocs-core/search/client and spread its result
into SearchDialog; let createFromSource use its default ZBSearch engine and export
staticGET. Preserve customized searches if present and adapt them using upstream source.
Use Mori to locate sources; verify releases against npm and upstream tags before selecting
new versions beyond the tested cohort.

Remove a project-local TypeScript compiler that shadows the shared Nix compiler. CI must
enter the same Nix shell for typechecking, linting, and formatting; do not keep old dlx pins.
Retain pnpm's workspace/lock and packageManager if it is the project's workflow, or create a
Bun lock if it already uses Bun. Keep frozen-lock installation in CI. For a configured release
age that blocks explicitly requested fresh pins, use a one-time install override rather than
weakening global settings. Run application Node-shebang commands under the retained Node
runtime or explicitly under Bun. Include the MDX generation step in typechecking.

Fix compiler/linter compatibility issues precisely. HAST className can be treated as unknown
before validating string/array forms. Mermaid render state should be keyed by chart and theme,
with asynchronous completion setting one result; avoid synchronous setState resets in effects.
Render with @zombie-mermaid/svg-renderer and register elkjs once before the first render.
Use TanStack's validator method in place of deprecated inputValidator. Merge template ignore
patterns with existing project ignores, including dependency-owned nix/tooling-sources.json.
Do not suppress errors broadly or delete custom diagram/editorial gates to obtain green tests.

## Validation and handoff

Make new Nix files visible with git add -N for the exact new paths; leave existing staging
alone. Verify the dependency-free canonical lock is byte-identical to the module's lock, and
nix flake lock and nix flake update preserve module revisions. Verify the custom dev tools
actually appear in nix develop. Run the existing project's complete check command, not just
Vite: editorial tests, terminology, navigation, diagram tests, typecheck, lint, format, build,
and internal links when present. Report pre-existing failures separately with evidence.

Inspect prerendered docs HTML, raw Markdown routes, static server-function data, and search
index. Query the actual Fumadocs staticClient against the exported index and require a known
existing page in the results. Test custom diagram rendering and preview routes as applicable.
Verify content hashes and custom grammar/component/font behavior were preserved. Leave a
migration report with the tested module/library versions, customization mapping, commands,
remaining warnings/limitations, and origins. A second run should preserve customizations and
produce no toolchain drift. Do not record a migration receipt until the checks pass.
```

## Reference files

- `target-versions.json` - Tested Fumadocs cohort; refresh alongside the fumadocs module, never guess versions from an old reference. nix-bun-flake and its toolchain always track the latest published release and are not listed here
- `flake.module.nix` - Unmanaged extension example retaining a pnpm/Node workflow beside the shared Bun toolchain

## Tools

No additional tools declared.

Blueprint runs also pre-approve Seihou setup tools.

## Migrations

<a id="migration-0_2e_1_2e_2-0_2e_2_2e_1"></a>

### 0.1.2 → 0.2.1

Run in the project using the library at `0.1.2`, with the blueprint installed and an authenticated agent provider. Seihou gives the agent the instructions below for the move to `0.2.1`.

```bash
seihou agent migrate upgrade-fumadocs --from 0.1.2 --to 0.2.1
```

# Fumadocs module 0.1.2 to 0.2.1

Follow the shared upgrade prompt. Adopt nix-bun-flake 0.3.0 and Fumadocs module
0.2.1, including Core/UI 16.16.2 and MDX 15.4.6. This edge tracks module versions,
not upstream library versions. For a legacy site without a Fumadocs application,
use agent run for adoption; do not record this edge without an actual 0.1.2 origin.

Replace the Orama static initializer with the Fumadocs staticClient, retain the
exported /api/search route, and verify real queries against its built index.
Use the Nix-provided TypeScript 7 compiler rather than a second local compiler.
Fix necessary source compatibility issues without rewriting documentation or
removing project-specific checks. Record this edge only after validation succeeds.

<a id="migration-0_2e_2_2e_1-0_2e_3_2e_0"></a>

### 0.2.1 → 0.3.0

Run in the project using the library at `0.2.1`, with the blueprint installed and an authenticated agent provider. Seihou gives the agent the instructions below for the move to `0.3.0`.

```bash
seihou agent migrate upgrade-fumadocs --from 0.2.1 --to 0.3.0
```

# Fumadocs module 0.2.1 to 0.3.0

Follow the shared upgrade prompt. Adopt nix-bun-flake 0.4.0 and Fumadocs module
0.3.0, including Core/UI 16.17.9 and MDX 15.4.10. This edge tracks module versions,
not upstream library versions. Do not record it without an actual 0.2.1 origin.

Replace the deprecated useDocsSearch and staticClient pair in the search dialog
with useStaticSearch({ locale }) from fumadocs-core/search/client, spreading its
result into SearchDialog and rendering SearchDialogList without items. Adapt
customized search dialogs the same way rather than discarding their changes.

Replace beautiful-mermaid with @zombie-mermaid/svg-renderer and elkjs. Browser
bundles must call registerElk with the default export of elkjs/lib/elk.bundled.js
once before the first render; load both lazily with the renderer. Keep custom
themes and interaction code. Compare rendered diagrams before and after, since
fixes in the fork can change layout.

Correct the start script to serve .output/public with --config ../../serve.json;
serve resolves the configuration relative to the served directory.

OpenAPI reference pages are opt-in. Enable docs.openapi only when the project has
an OpenAPI document and asks for API pages, set docs.openapi-spec to it, and pick
a docs.openapi-base-dir no authored content uses. Record this edge only after
validation succeeds.

<a id="migration-0_2e_3_2e_0-0_2e_6_2e_0"></a>

### 0.3.0 → 0.6.0

Run in the project using the library at `0.3.0`, with the blueprint installed and an authenticated agent provider. Seihou gives the agent the instructions below for the move to `0.6.0`.

```bash
seihou agent migrate upgrade-fumadocs --from 0.3.0 --to 0.6.0
```

# Fumadocs module 0.3.0 to 0.6.0

Follow the shared upgrade prompt. Adopt nix-bun-flake 0.6.1 and Fumadocs module
0.6.0, including Core/UI 16.18.4, MDX 15.5.3 and, when enabled, OpenAPI 12.6.0.
This edge tracks module versions, not upstream library versions.

Code blocks are highlighted by @pierre/highlights instead of Shiki. In
source.config.ts set rehypeCodeOptions to false and add rehypeCodeFromHighlighter
with createHighlights() from fumadocs-core/highlight/highlights, after
rehypeMermaid and before the default plugins. Type the callback with
Parameters<typeof rehypeCodeFromHighlighter>[0]. Move any custom Shiki themes or
languages to Highlights options, and check that every fence language the site
uses still highlights; replace a language Highlights lacks with text.
OpenAPI pages use createOpenAPIPageBase from fumadocs-openapi/ui/base with the
same highlighter. With OpenAPI enabled, declare shiki directly so the isolated
Bun install of the Nix site build can resolve it; verify nix build .#docs-site.

docs.openapi-spec may name a directory, and every .json, .yaml and .yml document
in it is rendered. Use this for a project with several OpenAPI documents rather
than editing src/lib/openapi.ts.

docs.svg-diagrams=true generates the semantic SVG diagram system. If the site
already has a hand-ported copy, compare it with the generated files, keep only
real customizations, and move authored diagrams under content/diagrams/.

The link check now starts at docs/index.html and skips only external URLs; the
old skip pattern also skipped the local server, so it never checked anything.
Expect it to find real broken links, and fix them. tsconfig.json excludes
agents/, and formatting ignores docs/plans, docs/masterplans and
docs/friction-log.

docs.font-flake defaults to empty, and the font copy step reads DOCS_FONT_FLAKE
first. A site that relied on the old default should set DOCS_FONT_FLAKE in an
ignored .envrc.local instead of committing a local path.

seihou update cannot update an application created by the fumadocs-site recipe,
because it refuses the recipe's files under .seihou/. Reapply the recipe with
--force, --with-migrations and every variable, then restore local edits to
managed files from a backup. Record this edge only after validation succeeds.
