{
  description = "Vladimir's Neovim configuration powered by NixVim";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixvim.url = "github:nix-community/nixvim";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";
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

      # The pinned Nixpkgs revision packages copilot.lua 3.0.4 and applies
      # an install hook for that version's layout. Version 3.2.6 has its own
      # language-server installer, so the old postInstall hook is incompatible.
      copilotLuaOverlay = final: prev: {
        vimPlugins = prev.vimPlugins // {
          copilot-lua = prev.vimPlugins.copilot-lua.overrideAttrs (old: {
            pname = "copilot.lua";
            version = "3.2.6";
            # buildVimPlugin has already materialized its default name from
            # the old version; update it explicitly to avoid a misleading
            # vimplugin-copilot.lua-3.0.4 derivation name.
            name = "copilot.lua-3.2.6";
            src = final.fetchFromGitHub {
              owner = "zbirenbaum";
              repo = "copilot.lua";
              tag = "v3.2.6";
              hash = "sha256-yw3KrsbRPtdoaCZ6SUEjaKR5uo3f8gvDv22lqNmPCSs=";
            };
            # Nixpkgs' hook rewrites the 3.0.4 nodejs.lua path and version.
            postInstall = "";
          });

          CopilotChat-nvim = prev.vimPlugins.CopilotChat-nvim.overrideAttrs (old: {
            dependencies = with final.vimPlugins; [
              copilot-lua
              plenary-nvim
            ];
          });
        };
      };

      # Unfree packages explicitly required by this Neovim configuration.
      allowedUnfreePackages = [
        "git-conflict.nvim"
        "copilot-language-server"
      ];

      # Evaluates standalone nixvim package for a given system
      mkNixvimPackage =
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [ copilotLuaOverlay ];
            config.allowUnfreePackages = allowedUnfreePackages;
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
            overlays = [ copilotLuaOverlay ];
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
                    overlays = [ copilotLuaOverlay ];
                    config.allowUnfreePackages = allowedUnfreePackages;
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
                    overlays = [ copilotLuaOverlay ];
                    config.allowUnfreePackages = allowedUnfreePackages;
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
