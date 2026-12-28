{ pkgs, lib, username, isCI ? false, ... }:
{
  imports = [
    ../../../configuration.nix
    ./hardware-configuration.nix
    ../../../modules/xremap
    ../../../modules/cachix
    ../../../modules/wm
    ../../../modules/game
    ../../../modules/mount
    ../../../modules/sops
    ../../../modules/vr
    ../../../modules/audio
    ../../../modules/network/wireguard/saffron.nix
  ]
  ++ lib.optionals (!isCI) [
    ../../../modules/secureboot.nix
  ];

  networking.hostName = "saffron";

  virtualisation.docker.enable = !isCI;
  programs.wireshark.enable = !isCI;
  programs.wireshark.package = pkgs.wireshark;
  users.users.${username}.extraGroups = lib.optionals (!isCI) [ "docker" "wireshark" ];

  hardware.brillo.enable = true;
  hardware.i2c.enable = true;
  programs.obs-studio.enableVirtualCamera = true;

  # Use kbuild to sign both VMware modules and install their .ko.cer files.
  boot.kernelPackages = pkgs.linuxPackages_latest.extend (final: prev: {
    vmware = prev.vmware.overrideAttrs {
      installPhase = ''
        runHook preInstall
        for module in vmmon-only vmnet-only; do
          make ${lib.escapeShellArgs final.kernelModuleMakeFlags} \
            -C "${final.kernel.dev}/lib/modules/${final.kernel.modDirVersion}/build" \
            M="$PWD/$module" INSTALL_MOD_PATH="$out" INSTALL_MOD_DIR=misc modules_install
        done
        runHook postInstall
      '';
    };
  });

  virtualisation.vmware.host.enable = !isCI;
  services.xserver.videoDrivers = lib.mkIf (!isCI) [ "vmware" ];

  services.tailscale.enable = true;

  environment.systemPackages = with pkgs; [
    xwayland-satellite
    alsa-utils
  ];

  boot.kernelModules = [ "v4l2loopback" ];
}
