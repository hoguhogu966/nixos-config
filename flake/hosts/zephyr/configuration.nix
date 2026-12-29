{ lib, username, self, pkgs, inputs, ... }:
{
  imports = [
    ./brew.nix
    ../../../modules/cachix
    ../../../modules/sops
    ../../../modules/services/atuin
    ../../../modules/services/cloudflared
    ../../../modules/services/web/startpage/https.nix
    ../../../modules/network/wireguard/zephyr.nix
  ];

  environment.systemPackages = with pkgs; [
    vim
  ];

  # Self-hosted atuin sync server; see modules/services/atuin.
  services.atuin-server.enable = true;

  # macOS tracks the Startpage relay by its resolved Nix store path.
  system.activationScripts.postActivation.text = lib.mkAfter ''
    (
      fw=/usr/libexec/ApplicationFirewall/socketfilterfw
      relay="$('${pkgs.coreutils}/bin/realpath' '${pkgs.socat}/bin/socat')"
      "$fw" --add "$relay"
      "$fw" --unblockapp "$relay"
    )
  '';

  power.sleep.computer = "never";

  # Idle sleep prevention alone does not cover a return to sleep after DarkWake.
  launchd.daemons.keep-awake.serviceConfig = {
    Label = "local.zephyr.keep-awake";
    ProgramArguments = [ "/usr/bin/caffeinate" "-is" ];
    KeepAlive = true;
  };

  nix.settings.experimental-features = "nix-command flakes";

  # Set Git commit hash for darwin-version.
  system.configurationRevision = self.rev or self.dirtyRev or null;

  # Used for backwards compatibility, please read the changelog before changing.
  # $ darwin-rebuild changelog
  system.stateVersion = 6;

  # The platform the configuration will be used on.
  nixpkgs.hostPlatform = "aarch64-darwin";
  system.primaryUser = username;
  nixpkgs.config.allowUnfree = true;

  users.users.${username} = {
    name = "${username}";
    home = "/Users/${username}";
  };
}
