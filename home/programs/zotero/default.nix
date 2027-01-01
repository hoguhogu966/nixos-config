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

  # The Wayback Machine returns HTTP 429 for this snapshot. Only replace
  # the affected pin so future nixpkgs updates can supply newer data.
  # onecrl.json comes from Mozilla's security-state collection:
  # https://firefox.settings.services.mozilla.com/v1/buckets/security-state/collections/onecrl/changeset?_expected=0
  zotero = zoteroPkgs.zotero.override {
    fetchurl =
      args:
      if args.hash or null == "sha256-dcYd2cPIGHZKqDBYOQra8i866wh4Owl17k7WYoDKbM4=" then
        zoteroPkgs.fetchurl {
          inherit (args) name;
          url = "file://${./onecrl.json}";
          hash = "sha256-PnGlsaRufeoWdiZ30GWGqE3jLh9mWB7MQHQqWypCk1s=";
        }
      else
        zoteroPkgs.fetchurl args;
  };
in
{
  home.packages = [ zotero ];
}
