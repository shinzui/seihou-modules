{ repoName = "seihou-modules"
, repoDescription = Some "Composable Seihou modules for bootstrapping projects"
, modules =
  [ { name = "docs-mori-bootstrap"
    , version = Some "0.1.0"
    , path = "modules/mori/docs-mori-bootstrap"
    , description = Some "Seed a documentation manifest, associate its documented project and register locally with Mori"
    , tags = [ "docs", "mori", "bootstrap" ]
    }
  , { name = "gcp-kube-env"
    , version = Some "0.2.0"
    , path = "modules/cloud/gcp-kube-env"
    , description = Some "Checkout-local GCP project and Kubernetes context through direnv, with a private kubeconfig and a configurable env filename defaulting to .envrc.local"
    , tags = [ "gcp", "kubernetes", "direnv", "environment" ]
    }
  , { name = "nix-haskell-flake"
    , version = Some "0.42.0"
    , path = "modules/haskell/nix-haskell-flake"
    , description = Some "Nix flake for Haskell projects consuming the haskell-nix-dev base flake (prebuilt GHC/HLS/cabal), with an exact canonical lock across feature toggles, an optional managed package-module import for composed scaffolds, an unmanaged user extension point, pinned nix2container service image support, an optional module-pinned okf CLI, local services, treefmt, and pre-commit hooks"
    , tags = [ "haskell", "nix", "flake", "devshell" ]
    }
  , { name = "haskell-keiro-project"
    , version = Some "0.4.1"
    , path = "modules/haskell/haskell-keiro-project"
    , description = Some "Six-package Keiro bootstrap with project-owned domain/API/test starters (Seihou 0.11.0.0+), OpenAPI, optional Mori inventory and managed Nix/test tooling"
    , tags = [ "haskell", "keiro", "service", "bootstrap" ]
    }
  , { name = "haskell-cli-app"
    , version = Some "0.6.0"
    , path = "modules/haskell/haskell-cli-app"
    , description = Some "Tested two-package Haskell CLI with project-owned source/Cabal/changelog starters (Seihou 0.11.0.0+), current GHC shells and managed Nix package/check outputs"
    , tags = [ "haskell", "cli", "bootstrap", "ghc2024" ]
    }
  , { name = "haskell-library"
    , version = Some "0.3.0"
    , path = "modules/haskell/haskell-library"
    , description = Some "Single-package Haskell library with project-owned starters (Seihou 0.11.0.0+), optional tasty tests and a managed Nix dev shell"
    , tags = [ "haskell", "library", "bootstrap", "ghc2024" ]
    }
  , { name = "git-init"
    , version = Some "0.2.0"
    , path = "modules/git/git-init"
    , description = Some "Initialize a local git repo (default branch master), seed .gitignore with .claude/, .agents/, and .seihou/manifest.json.tmp, and optionally create a private GitHub repo via `gh` under a configured org or username, optionally granting an organization team access"
    , tags = [ "git", "github", "bootstrap", "gitignore" ]
    }
  , { name = "repo-dir"
    , version = Some "0.2.0"
    , path = "modules/git/repo-dir"
    , description = Some "Create <repo.parentDir>/<repo.name> and bootstrap it by running git-init inside it with a matching GitHub repo; the GitHub user or organization comes from git.githubOwner, so per-context config picks the owner"
    , tags = [ "git", "github", "bootstrap", "context" ]
    }
  , { name = "nix-bun-flake"
    , version = Some "0.7.0"
    , path = "modules/typescript/nix-bun-flake"
    , description = Some "Nix flake for Bun + TypeScript projects with oxlint linting, oxfmt formatting (semicolon-free, sorted imports), a just task runner, optional git-hooks.nix pre-commit checks, opt-in pinned bun2nix build helpers, and pinned nix2container image support"
    , tags = [ "typescript", "bun", "nix", "flake", "oxc", "devshell" ]
    }
  , { name = "openapi-typescript-client"
    , version = Some "0.3.0"
    , path = "modules/typescript/openapi-typescript-client"
    , description = Some "Reusable ESM TypeScript 7 client with Orval generation, standard typed fetch output, and project-owned Bun workflows on nix-bun-flake"
    , tags = [ "typescript", "bun", "openapi", "orval", "client", "nix" ]
    }
  , { name = "fumadocs"
    , version = Some "0.6.2"
    , path = "modules/typescript/fumadocs"
    , description = Some "Fumadocs documentation site on TanStack Start + Vite, layered on nix-bun-flake's dev shell: a static-SPA docs app with self-hosted custom fonts, zombie-mermaid diagrams, an interactive zoom/pan/expand widget for every diagram, optional OpenAPI reference pages, and an optional Caddy container image built with nix2container"
    , tags = [ "typescript", "fumadocs", "docs", "mermaid", "vite", "tanstack", "openapi" ]
    }
  , { name = "openapi-typescript-client-dir"
    , version = Some "0.1.1"
    , path = "modules/typescript/openapi-typescript-client-dir"
    , description = Some "Create a new client directory and compose openapi-typescript-client with git-init inside it, including GitHub creation under a configurable owner"
    , tags = [ "typescript", "openapi", "client", "git", "github", "bootstrap" ]
    }
  , { name = "docs-microapp"
    , version = Some "0.1.0"
    , path = "modules/typescript/docs-microapp"
    , description = Some "Documentation reader with TanStack Start, React Aria, Highlights, local fonts and immutable content images"
    , tags = [ "typescript", "docs", "bun", "tanstack", "nix" ]
    }
  , { name = "nagare-docs-config"
    , version = Some "0.1.0"
    , path = "modules/cloud/nagare-docs-config"
    , description = Some "Project-owned protected Nagare Application config with independent service, hostname and image values"
    , tags = [ "nagare", "docs", "deployment" ]
    }
  ]
, recipes =
  [ { name = "fumadocs-site"
    , version = Some "0.1.0"
    , path = "recipes/fumadocs-site"
    , description = Some "Apply container-enabled Fumadocs, external writing skills and local Mori registration inside an existing checkout"
    , tags = [ "docs", "fumadocs", "container", "mori", "recipe" ]
    }
  , { name = "fumadocs-project"
    , version = Some "0.2.0"
    , path = "recipes/fumadocs-project"
    , description = Some "Create a directory and Git/GitHub repository with container-enabled Fumadocs, writing skills and local Mori registration"
    , tags = [ "docs", "fumadocs", "container", "mori", "recipe" ]
    }
  , { name = "haskell-library-repo"
    , version = Some "0.1.0"
    , path = "recipes/haskell-library-repo"
    , description = Some "Bootstrap a single-package Haskell library in a fresh git repo: applies haskell-library (which pulls in nix-haskell-flake) and then git-init last so the initial commit captures the full scaffold"
    , tags = [ "haskell", "library", "git", "bootstrap" ]
    }
  , { name = "haskell-cli-app-repo"
    , version = Some "0.1.1"
    , path = "recipes/haskell-cli-app-repo"
    , description = Some "Bootstrap a tested two-package Haskell CLI app in a fresh git repo: real core-to-CLI behavior, parser tests, GHC 9.12.4/9.14.1 shells, working Nix package/check outputs, then git-init last so the initial commit captures the full scaffold"
    , tags = [ "haskell", "cli", "git", "bootstrap" ]
    }
  , { name = "github-repo"
    , version = Some "0.1.0"
    , path = "recipes/github-repo"
    , description = Some "Prompt for a parent directory and folder name, create the folder, and run git-init inside it so it becomes a git repo with a matching GitHub repo under the context's git.githubOwner"
    , tags = [ "git", "github", "bootstrap", "context" ]
    }
  , { name = "openapi-typescript-client-repo"
    , version = Some "0.1.1"
    , path = "recipes/openapi-typescript-client-repo"
    , description = Some "Create a folder, scaffold an OpenAPI TypeScript client, and push its initial commit to a matching GitHub repository under git.githubOwner"
    , tags = [ "typescript", "openapi", "client", "git", "github", "bootstrap", "context" ]
    }
  , { name = "kikan-openapi-typescript-client-repo"
    , version = Some "0.1.0"
    , path = "recipes/kikan-openapi-typescript-client-repo"
    , description = Some "Scaffold a private Kikan OpenAPI TypeScript client repository under shinzui"
    , tags = [ "kikan", "typescript", "openapi", "client", "git", "github" ]
    }
  , { name = "docs-microapp-labs"
    , version = Some "0.1.0"
    , path = "recipes/docs-microapp-labs"
    , description = Some "Documentation reader and protected Nagare configuration with a native image and two-review deployment workflow"
    , tags = [ "docs", "nagare", "labs", "recipe" ]
    }
  ]
, blueprints =
  [ { name = "upgrade-haskell-nix2container"
    , version = Some "0.1.0"
    , path = "blueprints/upgrade-haskell-nix2container"
    , description = Some "Migrate Haskell service images to pinned nix2container with preserved image configuration, root files, custom inputs and explicit copy/export workflows"
    , tags = [ "haskell", "nix", "docker", "nix2container", "migration" ]
    }
  , { name = "upgrade-haskell-runtime"
    , version = Some "0.1.0"
    , path = "blueprints/upgrade-haskell-runtime"
    , description = Some "Preserved Haskell runtime adoption and ordered upgrades with independent native acceptance"
    , tags = [ "haskell", "nix", "runtime", "migration" ]
    }
  , { name = "upgrade-fumadocs"
    , version = Some "0.3.0"
    , path = "blueprints/upgrade-fumadocs"
    , description = Some "Upgrade existing Fumadocs sites to the shared Bun flake-parts modules while preserving custom content, package-manager workflows, fonts, CI gates, and Seihou ownership"
    , tags = [ "typescript", "fumadocs", "nix", "flake-parts", "migration" ]
    }
  , { name = "relaunch-fumadocs-docs"
    , version = Some "0.1.4"
    , path = "blueprints/relaunch-fumadocs-docs"
    , description = Some "Relaunch a legacy Fumadocs documentation site: rehearsed platform upgrade, writing skills, Mori registration, SVG diagrams, a source pin and release gates, then a measured restart-or-refresh assessment with a proposed page list"
    , tags = [ "typescript", "fumadocs", "docs", "migration", "diataxis", "mori" ]
    }
  , { name = "upgrade-haskell-flake-parts"
    , version = Some "0.1.0"
    , path = "blueprints/upgrade-haskell-flake-parts"
    , description = Some "Agent-driven, in-place migration of a shinzui Haskell project's Nix flake to the thin flake-parts structure on the haskell-nix-dev base flake (GHC 9.12.4 via mkDevShell, wiring split into nix/{haskell,treefmt,pre-commit}.nix, package build and custom checks moved to an unmanaged flake.module.nix), preserving every custom input/overlay/dev-tool/hook/check; reviews and builds but never commits"
    , tags = [ "haskell", "nix", "flake", "flake-parts", "migration", "devshell" ]
    }
  , { name = "haskell-keiro-service"
    , version = Some "0.4.0"
    , path = "blueprints/haskell-keiro-service"
    , description = Some "Agent-driven scaffold for an event-sourced Haskell service on the released Keiro runtime: a six-package vertical-slice layout with generated and hand-owned rings, Hackage-pinned dependencies, pg-migrate components, validated event streams, Settei configuration, real OpenTelemetry wiring, health and request-logging contracts, and a Keiro-DSL-first workflow."
    , tags = [ "haskell", "service", "keiro", "effectful", "event-sourcing", "bootstrap" ]
    }
  , { name = "fix-nix-haskell-flake-customizations"
    , version = Some "0.2.0"
    , path = "blueprints/fix-nix-haskell-flake-customizations"
    , description = Some "Agent-driven, in-place remediation of a repo that already consumes the nix-haskell-flake seihou module: upgrades the module to its latest version (seihou migrate + seihou run --force) and relocates every local edit made directly to a seihou-managed file into its unmanaged, upgrade-safe home — extra dev-shell tools in nix/haskell.nix move to flake.module.nix via haskellProject.extraDevPackages, custom .envrc exports move to .envrc.local, and extra process-compose processes move to process-compose.override.yaml — git-tracking the files Nix needs to see and proving dev-shell parity with nix print-dev-env; reviews and verifies but never commits"
    , tags = [ "haskell", "nix", "flake", "flake-parts", "seihou", "migration", "devshell" ]
    }
  ]
, prompts =
  [] : List { name : Text, version : Optional Text, path : Text, description : Optional Text, tags : List Text }
, judgements =
  [] : List { name : Text, version : Optional Text, path : Text, description : Optional Text, tags : List Text }
}
