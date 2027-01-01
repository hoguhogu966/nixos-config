{
  device,
  lib,
  pkgs,
  ...
}:
let
  # CI reads the same URL/key pairs before installing Nix.
  allCaches = builtins.fromJSON (builtins.readFile ./caches.json);
  selected = builtins.filter (cache: builtins.elem device cache.hosts) allCaches;
  hasProfile = selected != [ ];
  # Unlisted hosts keep their full cache list and Nix defaults.
  caches = if hasProfile then selected else allCaches;
in
{
  environment.systemPackages = [ pkgs.cachix ];

  nix.settings = {
    # NixOS and nix-darwin add cache.nixos.org and its key separately.
    substituters = map (cache: cache.url) caches;
    trusted-public-keys = map (cache: cache.key) caches;

    # Reuse signed outputs from CI even for derivations with allowSubstitutes = false.
    always-allow-substitutes = lib.mkIf hasProfile true;
    # Retry a miss soon after CI publishes a newly built path.
    narinfo-cache-negative-ttl = lib.mkIf hasProfile 300;
  };
}
