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

      # Pin the latest copilot.lua release available in nixpkgs.
      # Override nixpkgs' older plugin version with the current upstream release.
      copilotLuaSourceOverlay = final: prev: {
        vimPlugins = prev.vimPlugins // {
          copilot-lua = prev.vimPlugins.copilot-lua.overrideAttrs (_: {
            src = prev.fetchFromGitHub {
              owner = "zbirenbaum";
              repo = "copilot.lua";
              tag = "v3.2.6";
              hash = "sha256-yw3KrsbRPtdoaCZ6SUEjaKR5uo3f8gvDv22lqNmPCSs=";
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
