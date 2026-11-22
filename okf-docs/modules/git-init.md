---
type: SeihouModule
title: git-init
description: Initialize a local git repo (default branch master), seed .gitignore
  with .claude/, .agents/, and .seihou/manifest.json.tmp, and optionally create a
  private GitHub repo via `gh` under a configured org or username, optionally granting
  an organization team access
resource: seihou://seihou-modules/modules/git/git-init
tags:
- git
- github
- bootstrap
- gitignore
status: stable
generated:
  by: seihou-okf-extension/0.16.0.2
seihouMigrationEdges: []
version: 0.2.0
---

# git-init

Initialize a local git repo (default branch master), seed .gitignore with .claude/, .agents/, and .seihou/manifest.json.tmp, and optionally create a private GitHub repo via `gh` under a configured org or username, optionally granting an organization team access

**Version:** 0.2.0

## When to use

Use this module to generate or manage the files listed under Generation steps.

## How to use

Run from the project directory. Supply the required Variables through Seihou configuration, its prompts or `--var KEY=VALUE`.

If the artifact is not installed, set `REGISTRY_GIT_URL` to the Git URL of its publishing registry and run:

```bash
seihou install "$REGISTRY_GIT_URL" --module git-init
```

```bash
seihou run git-init --dry-run
seihou run git-init
```

Review the planned files and commands in the preview. Applying the plan writes the files, runs the declared commands and records the application in the project manifest.

## Declaration metadata

- description: ``Initialize a local git repository (default branch master), append .claude/, .agents/, and .seihou/manifest.json.tmp to .gitignore, and optionally create a GitHub repo via `gh repo create` (defaults to private) under a configured org or username, optionally granting an organization team access to the new repo. The owner and team are read from the `git.githubOwner` and `git.githubTeam` variables, which are most useful when set per context or globally, e.g. `seihou config set git.githubOwner <org-or-user> --context <ctx>`.``

## Dependencies

This module has no dependencies.

## Variables

- `git.defaultBranch` — text, required, default `master`, matching `[A-Za-z0-9._/-]+`. Initial branch name passed to `git init -b`. Defaults to master.
- `git.initialCommit` — boolean, optional, default `true`. If true, stage everything currently in the project and create an `Initial commit` after `git init`.
- `git.createGithub` — boolean, optional, default `false`. If true, create a remote GitHub repository via `gh repo create` and push the initial commit. Requires the GitHub CLI (`gh`) to be installed and authenticated.
- `git.githubOwner` — text, optional. GitHub org or username under which the repo should be created. Required when `git.createGithub` is true. Recommended to set via `seihou config set git.githubOwner <value> --global` so it is reused across projects.
- `git.repoName` — text, optional, matching `[A-Za-z0-9._-]+`. Name of the GitHub repo to create. Required when `git.createGithub` is true. Typically the same as the project name / current directory name.
- `git.githubVisibility` — text, optional, default `private`, matching `private|public|internal`. Visibility of the GitHub repo: `private`, `public`, or `internal`. Defaults to `private`. Only used when `git.createGithub` is true.
- `git.githubTeam` — text, optional, matching `[A-Za-z0-9._-]+`. Slug of an organization team to grant access to the new repo (e.g. `tan-engineers`). Only valid when `git.githubOwner` is an organization. Leave unset to skip. Recommended to set per context: `seihou config set git.githubTeam <slug> --context <ctx>`.
- `git.githubTeamPermission` — text, optional, default `push`, matching `pull|triage|push|maintain|admin`. Permission granted to `git.githubTeam`: `pull`, `triage`, `push`, `maintain`, or `admin`. Defaults to `push`. Only used when `git.githubTeam` is set.

## Exports

No exports declared.

## Prompts

- `git.defaultBranch` — `Initial git branch name?`
- `git.initialCommit` — ``Create an initial commit after `git init`?``
- `git.createGithub` — ``Create a GitHub repo with `gh repo create`?``
- `git.githubOwner` — ``GitHub org or username? (tip: set globally with `seihou config set git.githubOwner <value> --global`)`` — when `Eq git.createGithub true`
- `git.repoName` — `GitHub repo name?` — when `Eq git.createGithub true`
- `git.githubVisibility` — `GitHub repo visibility?` (choices: `private`, `public`, `internal`) — when `Eq git.createGithub true`
- `git.githubTeam` — ``Organization team to grant access? (slug; tip: set per context with `seihou config set git.githubTeam <slug> --context <ctx>`)`` — when `Eq git.createGithub true`
- `git.githubTeamPermission` — `Team permission?` (choices: `pull`, `triage`, `push`, `maintain`, `admin`) — when `Eq git.createGithub true && IsSet git.githubTeam`

## Generation steps

- `Template` `gitignore.tpl` → `.gitignore` (appends one line to a file another module owns, if absent) — Managed: owned and reconciled by Seihou updates

## Commands

- `git init -b {{git.defaultBranch}}` (application command)
- `git add -A && (git diff --cached --quiet || git -c commit.gpgsign=false commit -m 'Initial commit')` — when `Eq git.initialCommit true` (application command)
- `gh repo create {{git.githubOwner}}/{{git.repoName}} --private --source=. --remote=origin --push` — when `Eq git.createGithub true && Eq git.githubVisibility "private"` (application command)
- `gh repo create {{git.githubOwner}}/{{git.repoName}} --public --source=. --remote=origin --push` — when `Eq git.createGithub true && Eq git.githubVisibility "public"` (application command)
- `gh repo create {{git.githubOwner}}/{{git.repoName}} --internal --source=. --remote=origin --push` — when `Eq git.createGithub true && Eq git.githubVisibility "internal"` (application command)
- `gh api -X PUT /orgs/{{git.githubOwner}}/teams/{{git.githubTeam}}/repos/{{git.githubOwner}}/{{git.repoName}} -f permission={{git.githubTeamPermission}} --silent` — when `Eq git.createGithub true && IsSet git.githubTeam` (application command)
