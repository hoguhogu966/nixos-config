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

  networking.interfaces.enp10s0.ipv4.addresses = [{
    address = "192.168.0.92";
    prefixLength = 24;
  }];

  hardware.brillo.enable = true;
  hardware.i2c.enable = true;
  programs.obs-studio.enableVirtualCamera = true;

  # vmware
  virtualisation.vmware.host.enable = !isCI;
  services.xserver.videoDrivers = lib.mkIf (!isCI) [ "vmware" ];

  services.tailscale.enable = true;

  environment.systemPackages = with pkgs; [
    xwayland-satellite
    alsa-utils
  ];

  boot.kernelModules = [ "v4l2loopback" ];
}
