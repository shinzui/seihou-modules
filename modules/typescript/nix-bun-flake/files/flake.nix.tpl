{
  description = "{{project.description}}";

  # Module-owned revisions move with module releases. All inputs stay declared
  # across feature toggles, so every project shares the shipped lock.
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/332be32d7d0c4a8958a51915e145e99171b16107";
    flake-parts = {
      url = "github:hercules-ci/flake-parts/ea2630b7470978622c7689a1ff75d2b389175399";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    pre-commit-hooks = {
      url = "github:cachix/git-hooks.nix/26f3f17f0d64137a569aa30ad953a59ab6662be2";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    bun2nix = {
      url = "github:nix-community/bun2nix/0f2a1f0b6f42cebe3b149bf62d38754c5e0e9729";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };
    # nix2container v1.1.0; available to unmanaged image definitions.
    nix2container = {
      url = "github:nlewo/nix2container/e503eb81630a0c5d7ec244e08e0733650235d8f1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ flake-parts, nixpkgs, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "aarch64-darwin" "aarch64-linux" "x86_64-linux" ];
      imports = [
        ./nix/bun.nix
        {{#if Eq nix.bun2nix true}}
        ./nix/bun2nix-module.nix
        {{/if}}
        {{#if Eq nix.pre-commit true}}
        ./nix/pre-commit.nix
        {{/if}}
      ]
      {{#if IsSet nix.package-module}}
      ++ nixpkgs.lib.optional (builtins.pathExists ./{{nix.package-module}}) ./{{nix.package-module}}
      {{/if}}
      ++ nixpkgs.lib.optional (builtins.pathExists ./flake.module.nix) ./flake.module.nix;
    };
}
