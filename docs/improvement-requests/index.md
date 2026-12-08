---
okf_version: "0.2"
---

# Files

- [profile.dhall](profile.dhall)

# Improvement Request

- [Add a starter for a Mori app](add-a-starter-for-a-mori-app.md) - Provide a module and recipe that generate a building, testable webhook daemon on `mori-app` with its pins, configuration, selectors and registration instructions, so the third Mori app starts from a working receiver instead of a day of copying from the first two.
- [Make the haskell-keiro-project seed pass its own format gate](make-the-haskell-keiro-project-seed-pass-its-own-format-gate.md) - Seed files that the treefmt configuration installed by nix-haskell-flake leaves unchanged, and stop requiring leading-comma dependencies that cabal-gild rewrites, so the first commit of a fresh seed passes its own pre-commit hook.
- [Stop the haskell-keiro-project seed doubling the generated module root](stop-the-haskell-keiro-project-seed-doubling-the-generated-module-root.md) - Seed and document a workspace manifest whose generated modules land at <Namespace>.<Aggregate>.Generated.* instead of <Namespace>.<Namespace>.*.
