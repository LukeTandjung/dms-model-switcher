{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
  };
  outputs = {nixpkgs, ...}: let
    forAllSystems = function:
      nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed (
        system: function nixpkgs.legacyPackages.${system}
      );
  in {
    formatter = forAllSystems (pkgs: pkgs.alejandra);
    packages = forAllSystems (pkgs: {
      devenv = pkgs.devenv;
      model-switch = pkgs.callPackage ./nix/model-switch.nix { };
      dms-plugin = pkgs.callPackage ./nix/dms-plugin.nix { };
      default = pkgs.callPackage ./nix/model-switch.nix { };
    });
  };
}
