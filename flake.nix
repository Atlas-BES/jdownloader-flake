{
  description = "JDownloader 2 — download manager packaged for NixOS and Home Manager";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      lib = nixpkgs.lib;

      # The launcher is pure Java, so every platform with a JRE works.
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = lib.genAttrs systems;

      # JDownloader's licence is not a free one. Let the flake's own nixpkgs
      # instance accept unfree packages so `nix build .#` works out of the box.
      pkgsFor =
        system:
        import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };

      mkJDownloader2 =
        system:
        (pkgsFor system).callPackage ./packages/jdownloader2.nix {
          sources = import ./sources.nix;
        };
    in
    {
      packages = forAllSystems (
        system:
        let
          jdownloader2 = mkJDownloader2 system;
        in
        {
          inherit jdownloader2;
          default = jdownloader2;
        }
      );

      apps = forAllSystems (system: {
        jdownloader2 = {
          type = "app";
          program = "${self.packages.${system}.jdownloader2}/bin/jdownloader2";
          meta.description = "JDownloader 2 download manager";
        };
        default = self.apps.${system}.jdownloader2;
      });

      overlays = {
        jdownloader2 = final: _prev: {
          jdownloader2 = self.packages.${final.stdenv.hostPlatform.system}.jdownloader2;
        };
        default = self.overlays.jdownloader2;
      };

      nixosModules = {
        # Wrap the module file so it can see the flake's own `self` without
        # being flake-aware itself.
        jdownloader2 =
          { config, lib, pkgs, ... }:
          import ./modules/nixos.nix {
            inherit config lib pkgs;
            defaultPackage = self.packages.${pkgs.stdenv.hostPlatform.system}.jdownloader2;
          };
        default = self.nixosModules.jdownloader2;
      };

      homeManagerModules = {
        jdownloader2 =
          { config, lib, pkgs, ... }:
          import ./modules/home-manager.nix {
            inherit config lib pkgs;
            defaultPackage = self.packages.${pkgs.stdenv.hostPlatform.system}.jdownloader2;
          };
        default = self.homeManagerModules.jdownloader2;
      };

      # Some configurations import Home Manager modules under this name.
      homeModules = self.homeManagerModules;
    };
}