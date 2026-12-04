{
  description = "Vladimir's Neovim configuration powered by NixVim";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixvim.url = "github:nix-community/nixvim";
  };

  outputs =
    {
      self,
      nixpkgs,
      nixvim,
      ...
    }@inputs:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      forAllSystems = nixpkgs.lib.genAttrs systems;

      # Unfree packages explicitly required by this Neovim configuration.
      allowedUnfreePackages = [
        "git-conflict.nvim"
        "copilot-language-server"
      ];

      # nixpkgs' copilot.lua v3.0.4 source hash no longer matches the
      # GitHub archive returned for its tag. Keep the package version while
      # correcting the fixed-output source hash observed from that archive.
      copilotLuaSourceOverlay = final: prev: {
        vimPlugins = prev.vimPlugins // {
          copilot-lua = prev.vimPlugins.copilot-lua.overrideAttrs (_: {
            src = prev.fetchFromGitHub {
              owner = "zbirenbaum";
              repo = "copilot.lua";
              tag = "v3.0.4";
              hash = "sha256-kDQOm7/N6T7wOw1JlkcxNMnQrDE4oTRyGCZkvT8HZQw=";
            };
          });
        };
      };

      # Evaluates standalone nixvim package for a given system
      mkNixvimPackage =
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfreePackages = allowedUnfreePackages;
            overlays = [ copilotLuaSourceOverlay ];
          };
        in
        (nixvim.lib.evalNixvim {
          modules = [
            { nixpkgs.pkgs = pkgs; }
            ./modules
          ];
        }).config.build.package;

      # Evaluates nixvim test derivation for flake check
      mkNixvimTest =
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfreePackages = allowedUnfreePackages;
          };
        in
        (nixvim.lib.evalNixvim {
          modules = [
            { nixpkgs.pkgs = pkgs; }
            ./modules
          ];
        }).config.build.test;
    in
    {
      # Standalone packages: `nix run github:withoutboat/nix-neovim` or `nix build`
      packages = forAllSystems (system: {
        default = mkNixvimPackage system;
        neovim = mkNixvimPackage system;
      });

      # Flake checks: `nix flake check`
      checks = forAllSystems (system: {
        default = mkNixvimTest system;
      });

      # Home Manager modules (for import in withoutboat/nix-home)
      homeManagerModules = {
        default =
          { lib, ... }:
          {
            imports = [
              nixvim.homeModules.default
              {
                programs.nixvim = {
                  enable = lib.mkDefault true;
                  defaultEditor = lib.mkDefault true;
                  # Keep the Neovim package set isolated, but allow only the
                  # unfree packages explicitly required by this configuration.
                  nixpkgs = {
                    useGlobalPackages = lib.mkForce false;
                    config.allowUnfreePackages = allowedUnfreePackages;
                    overlays = [ copilotLuaSourceOverlay ];
                  };
                  imports = [
                    ./modules
                  ];
                };
              }
            ];
          };
      };

      # Alias for modern Home Manager module convention
      homeModules.default = self.homeManagerModules.default;

      # NixOS modules
      nixosModules = {
        default =
          { lib, ... }:
          {
            imports = [
              nixvim.nixosModules.default
              {
                programs.nixvim = {
                  enable = lib.mkDefault true;
                  defaultEditor = lib.mkDefault true;
                  # Keep the Neovim package set isolated, but allow only the
                  # unfree packages explicitly required by this configuration.
                  nixpkgs = {
                    useGlobalPackages = lib.mkForce false;
                    config.allowUnfreePackages = allowedUnfreePackages;
                    overlays = [ copilotLuaSourceOverlay ];
                  };
                  imports = [
                    ./modules
                  ];
                };
              }
            ];
          };
      };

      # Direct NixVim module export for standalone eval reuse
      nixvimModules.default = ./modules;
    };
}
