{
  inputs,
  username,
  isCI ? false,
  ...
}:
let
  inherit (inputs) nixpkgs home-manager nixvim nix-ld xremap-flake noctalia my-dotfiles lanzaboote xwayland-satellite sops-nix;
in
nixpkgs.lib.nixosSystem {
  system = "x86_64-linux";
  specialArgs = {
    device = "saffron";
    inherit isCI inputs username;
  };
  modules = [
    ./configuration.nix
    sops-nix.nixosModules.sops
    xremap-flake.nixosModules.default
    nix-ld.nixosModules.nix-ld
    { programs.nix-ld.dev.enable = true; }
  ]
  ++ nixpkgs.lib.optionals (!isCI) [
    ../../../nvidia
    lanzaboote.nixosModules.lanzaboote
  ]
  ++ [
    {
      nixpkgs.overlays = [
        xwayland-satellite.overlays.default
        (final: prev: {
          buzz-sidecars = final.callPackage ../../../pkgs/buzz-sidecars.nix { };
          buzz-desktop = final.callPackage ../../../pkgs/buzz-desktop.nix {
            inherit (final) buzz-sidecars;
          };
          ink = final.callPackage ../../../pkgs/ink.nix { };
          effectcraft = final.callPackage ../../../pkgs/effectcraft.nix { };
          souieba = final.callPackage ../../../pkgs/souieba.nix { };
          rea = final.callPackage ../../../pkgs/rea.nix { };
          ollama = final.callPackage ../../../pkgs/ollama.nix {
            ollama = inputs.nixpkgs-unstable.legacyPackages.${final.stdenv.hostPlatform.system}.ollama;
          };
          # WirePlumber 0.5.18+ fixes profile handling around monitor DPMS
          # wake-ups (find-best-profile route availability ranking, default
          # node restore). The stable nixpkgs channel still ships 0.5.14.
          wireplumber = inputs.nixpkgs-unstable.legacyPackages.${final.stdenv.hostPlatform.system}.wireplumber;
          herdr-app = final.callPackage ../../../pkgs/herdr-app.nix { };
          herdr-core = final.callPackage ../../../pkgs/herdr-core.nix { };
          gitea-cli = final.callPackage ../../../pkgs/gitea-cli.nix { };
        })
      ];
    }

    home-manager.nixosModules.home-manager {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "backup";
        extraSpecialArgs = {
          inherit
            inputs
            isCI
            my-dotfiles
            username
          ;
          device = "saffron";
          nixvim-module = nixvim.homeModules.nixvim;
        };
        users.${username} = {
          imports = [
            noctalia.homeModules.default
            ../../../home/saffron.nix
          ];
        };
      };
    }
  ];
}
