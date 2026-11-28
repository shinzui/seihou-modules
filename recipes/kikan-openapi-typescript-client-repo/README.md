# kikan-openapi-typescript-client-repo

Create a private GitHub repository at `shinzui/<project.name>` with the initial
OpenAPI TypeScript client scaffold. The package starts with a sample OpenAPI
schema and is private. The onboarding caller installs the provider's schema and
verifies the generated client in a subsequent commit.

The recipe extends version 0.1.1 of the base recipe and fixes the owner and
visibility. Seihou checks these values before creating the target directory.
The invocation directory keeps Seihou's wrapper state. The destination directory
holds the Git checkout and the generated client.

[Base recipe](mori://shinzui/seihou-modules/templates/openapi-typescript-client-repo)

Install the recipe, its base and the modules called by the wrapper.

```bash
seihou install https://github.com/shinzui/seihou-modules.git \
  --module kikan-openapi-typescript-client-repo \
  --module openapi-typescript-client-repo \
  --module openapi-typescript-client-dir \
  --module openapi-typescript-client \
  --module nix-bun-flake \
  --module git-init
```

Run it from a staging directory with an authenticated GitHub CLI. Add
`--dry-run` to preview the wrapper.

```bash
seihou run kikan-openapi-typescript-client-repo --no-save-prompted \
  --var "repo.parentDir=$PWD/clients" \
  --var project.name=example-ts-client \
  --var 'project.description=TypeScript client for the Example API' </dev/null
```
