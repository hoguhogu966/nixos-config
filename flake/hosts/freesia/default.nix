{
  self,
  inputs,
  username,
  isCI ? false,
  ...
}:
let
inherit (inputs) nix-darwin nix-homebrew brew-nix homebrew-core homebrew-cask homebrew-bundle home-manager nixvim my-dotfiles sops-nix;
in
nix-darwin.lib.darwinSystem {
  specialArgs = { inherit self inputs username; };
  modules = [
    ./configuration.nix
    home-manager.darwinModules.home-manager
    ../../../modules/cachix
    ../../../modules/sops
    sops-nix.darwinModules.sops

    nix-homebrew.darwinModules.nix-homebrew
    ({ pkgs, ... }: {
      nix-homebrew = {
        enable = true;
        user = username;
        autoMigrate = true;
        taps = {
          "homebrew/homebrew-core" = homebrew-core;
          "homebrew/homebrew-cask" = homebrew-cask;
          "homebrew/homebrew-bundle" = homebrew-bundle;
          # Local tap for version-pinned casks. Homebrew 7 refuses to load cask files
          # outside a tap, so the pinned definitions live in ./homebrew-tap. The key is
          # the tap's directory name (`<user>/homebrew-<repo>`), and `homebrew.taps` picks
          # up the attribute names, so the tap is also listed in the generated Brewfile.
          "siokonbu966/homebrew-casks" = pkgs.runCommandLocal "homebrew-casks" { } ''
            mkdir -p $out
            cp -R ${./homebrew-tap}/. $out/
          '';
        };
        mutableTaps = false;
      };
    })
    ({ config, ... }: {
      homebrew.taps = builtins.attrNames config.nix-homebrew.taps;
    })
    {
      nixpkgs.overlays = [
        brew-nix.overlays.default
        (final: prev: {
          omniwm = final.callPackage ../../../pkgs/omniwm.nix { };
          ink = final.callPackage ../../../pkgs/ink.nix { };
          effectcraft = final.callPackage ../../../pkgs/effectcraft.nix { };
          souieba = final.callPackage ../../../pkgs/souieba.nix { };
          rea = final.callPackage ../../../pkgs/rea.nix { };
          plamonic = final.callPackage ../../../pkgs/plamonic.nix { };
          gitea-cli = final.callPackage ../../../pkgs/gitea-cli.nix { };
          ollama = final.callPackage ../../../pkgs/ollama.nix {
            ollama = inputs.nixpkgs-unstable.legacyPackages.${final.stdenv.hostPlatform.system}.ollama;
          };
          protobuf = prev.protobuf.overrideAttrs (_: {
            doCheck = false;
          });
        })
      ];
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "backup";
        extraSpecialArgs = {
          inherit isCI;
          inherit
            inputs
            my-dotfiles
            username
          ;
          nixvim-module = nixvim.homeModules.nixvim;
          device = "freesia";
        };
        users.${username} = import ../../../home/freesia.nix;
      };
      nixpkgs.config.allowUnfree = true;
    }
  ];
}
