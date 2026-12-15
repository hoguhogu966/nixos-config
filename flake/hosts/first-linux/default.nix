{
  inputs,
  username,
  ...
}:
let
  inherit (inputs) nixpkgs home-manager nixvim nix-ld xwayland-satellite my-dotfiles noctalia;
in
nixpkgs.lib.nixosSystem {
  system = "x86_64-linux";
  specialArgs = {
    device = "saffron";
    inherit inputs username;
  };
  modules = [
    ./configuration.nix
    ../../../nvidia
    nix-ld.nixosModules.nix-ld
    { programs.nix-ld.dev.enable = true; }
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
          gitea-cli = final.callPackage ../../../pkgs/gitea-cli.nix { };
          herdr-app = final.callPackage ../../../pkgs/herdr-app.nix { };
          herdr-core = final.callPackage ../../../pkgs/herdr-core.nix { };
          ollama = final.callPackage ../../../pkgs/ollama.nix {
            ollama = inputs.nixpkgs-unstable.legacyPackages.${final.stdenv.hostPlatform.system}.ollama;
          };
        })
      ];
    }

    home-manager.nixosModules.home-manager {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "backup";
        extraSpecialArgs = {
          isCI = false;
          inherit
            inputs
            my-dotfiles
            username
          ;
          device = "saffron";
          nixvim-module = nixvim.homeModules.nixvim;
        };
        users.crocus = {
          imports = [
            noctalia.homeModules.default
            ../../../home/saffron.nix
            ../../../home/programs/colima
          ];
        };
      };
    }
  ];
}
