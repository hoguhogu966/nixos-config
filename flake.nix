{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    my-dotfiles = {
      url = "github:Siokonbu966/dotfiles";
      flake = false;
    };
    nixvim = {
      url = "github:nix-community/nixvim/nixos-26.05";
    };
    nix-ld = {
      url = "github:Mic92/nix-ld";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-wsl.url = "github:nix-community/NixOS-WSL/main";
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    xremap-flake.url = "github:xremap/nix-flake";
    nix-homebrew = {
      url = "github:zhaofengli/nix-homebrew";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    brew-nix = {
      url = "github:BatteredBunny/brew-nix";
      inputs.brew-api.follows = "brew-api";
      inputs.nix-darwin.follows = "nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    brew-api = {
      url = "github:BatteredBunny/brew-api";
      flake = false;
    };
    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };
    homebrew-bundle = {
      url = "github:homebrew/homebrew-bundle";
      flake = false;
    };
    bedrock-on-linux = {
      url = "github:Wyze3306/BedrockOnLinux";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    noctalia = {
      url = "github:noctalia-dev/noctalia/v5.4.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-parts.url = "github:hercules-ci/flake-parts";
    late-sh.url = "github:mpiorowski/late-sh";
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # check update
    herdr = {
      url = "github:herdrdev/herdr/v0.9.1";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    opencode.url = "github:anomalyco/opencode/v2.1.4";
    # color-dis-bot: local Discord bot flake (~/src/tool/color_dis_bot),
    # used by modules/services/dev/color-dis-bot as a launchd service.
    color-dis-bot.url = "path:/Users/zephyr/src/tool/color_dis_bot";
    i-have-adhd = {
      url = "github:ayghri/i-have-adhd";
      flake = false;
    };
    yomiyasu = {
      url = "github:nanaism/yomiyasu";
      flake = false;
    };
    security-audit = {
      url = "github:cloudflare/security-audit-skill";
      flake = false;
    };
    web-quality-skills = {
      url = "github:addyosmani/web-quality-skills";
      flake = false;
    };
    anthropic-skills = {
      url = "github:anthropics/skills";
      flake = false;
    };
    css-best-practices = {
      url = "github:SantosAlarcon/css-best-practices";
      flake = false;
    };
    css-animations = {
      url = "github:agents-inc/skills";
      flake = false;
    };
    xwayland-satellite = {
      url = "github:Supreeeme/xwayland-satellite/v0.8.3";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    niri-flake = {
      url = "github:sodiboo/niri-flake";
      inputs = {
        niri-stable.follows = "";
        niri-unstable.follows = "";
        nixpkgs.follows = "nixpkgs";
        nixpkgs-stable.follows = "nixpkgs";
        xwayland-satellite-stable.follows = "";
        xwayland-satellite-unstable.follows = "";
      };
    };
    kopuz.url = "github:Kopuz-org/kopuz";
    nix-secure-enclave-key = {
      url = "github:ryoppippi/nix-secure-enclave-key/v0.2.2";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hermes-agent = {
      url = "github:NousResearch/hermes-agent";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    pentect = {
      url = "github:Akagumi-Inc/pentect";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
  };

  outputs = {
    self,
    flake-parts,
    ...
  }@inputs:
  let
    username = "crocus";
  in
  flake-parts.lib.mkFlake { inherit inputs; } {
    flake = {
      darwinConfigurations = {
        "freesia" = import ./flake/hosts/freesia {
          inherit self inputs username;
        };

        "freesia-ci" = import ./flake/hosts/freesia {
          inherit self inputs username;
          isCI = true;
        };

        "zephyr" = import ./flake/hosts/zephyr {
          username = "zephyr";
          inherit self inputs;
        };

        "first-darwin" = import ./flake/hosts/first-darwin {
          inherit self inputs username;
        };
      };

      nixosConfigurations = {
        wsl = import ./flake/hosts/wsl {
          inherit inputs username;
        };

        surface = import ./flake/hosts/surface {
          inherit inputs username;
        };

        crinum = import ./flake/hosts/crinum {
          inherit inputs username;
        };

        saffron = import ./flake/hosts/saffron {
          inherit inputs username;
        };

        saffron-ci = import ./flake/hosts/saffron {
          inherit inputs username;
          isCI = true;
        };

        "first-linux" = import ./flake/hosts/first-linux {
          inherit inputs username;
        };
      };
    };
  };
}
