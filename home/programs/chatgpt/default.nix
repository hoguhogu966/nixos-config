{ inputs, pkgs, ... }:
let
  # The desktop app is unfree, so nixpkgs-unstable's legacyPackages would reject
  # it without a separate allowUnfree config.
  chatgpt = (import inputs.nixpkgs-unstable {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  }).chatgpt;
in
{
  home.packages = [ chatgpt ];
}
