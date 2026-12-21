{
  description = "Munin for Linux: always-on game clipping, from its published AppImage";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      # Munin's own programs aren't free software. This package set allows
      # that one package and nothing else, so `nix run` works; through the
      # overlay your own nixpkgs settings decide, as for any package.
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfreePredicate = p: nixpkgs.lib.getName p == "munin-clips";
      };
    in
    {
      packages.${system} = {
        munin-clips = pkgs.callPackage ./nix/package.nix { };
        default = self.packages.${system}.munin-clips;
      };

      overlays.default = final: prev: {
        munin-clips = final.callPackage ./nix/package.nix { };
      };
    };
}
