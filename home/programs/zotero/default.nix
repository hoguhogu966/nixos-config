{ pkgs, ... }:
let
  # Keep the EOL Firefox ESR exception local to Zotero until it moves off ESR 140.
  zoteroPkgs = import pkgs.path {
    inherit (pkgs.stdenv.hostPlatform) system;
    config = {
      allowUnfree = true;
      permittedInsecurePackages = [ "firefox-esr-140-bin-unwrapped-140.17.0esr" ];
    };
  };
in
{
  home.packages = [ zoteroPkgs.zotero ];
}
