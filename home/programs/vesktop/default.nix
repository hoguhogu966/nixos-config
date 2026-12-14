{ inputs, pkgs, ... }:
let
  vesktop = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.vesktop;
in
{
  home.packages = [ vesktop ];
}
