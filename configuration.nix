# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ pkgs, inputs, username, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./modules/font.nix
      ./modules/boot.nix
      ./modules/i18n.nix
      ./modules/logitech.nix
      ./modules/fontconfig.nix
    ];


  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";
  
  networking.nameservers = [ "192.168.0.1" "8.8.8.8" ];
  networking.defaultGateway = "192.168.0.1";

  # Enable networking
  networking.networkmanager.enable = true;

  # bluetooth setting
  hardware.bluetooth.enable = true;
  hardware.enableAllFirmware = true;

  # Set your time zone.
  time.timeZone = "Asia/Tokyo";

  # Configure keymap in X11
  # services.xserver.xkb = {
  #   layout = "jp";
  #   variant = "";
  # };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  security.polkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;

    extraConfig.pipewire = {
      "context.properties" = {
        "default.clock.rate" = 48000;
        "default.clock.min-quantum" = 1024;
        "default.clock.max-quantum" = 2048;
      };
    };
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.${username} = {
    isNormalUser = true;
    description = username;
    extraGroups = [
      "networkmanager"
      "wheel"
      "inputs"
      "video"
      "i2c"
      "kvm"
    ];
    shell = pkgs.zsh;
    packages = with pkgs; [
    #  thunderbird
    ];
  };

  programs = {
    zsh.enable = true;
    # Install firefox.
    firefox.enable = true;
    # On Linux Firefox is built with MOZ_SYSTEM_POLICIES and reads
    # /etc/firefox/policies/policies.json *instead of* the Home Manager
    # wrapper's distribution/policies.json whenever the former exists
    # (EnterprisePoliciesParent.sys.mjs, JSONPoliciesProvider). The NixOS
    # module always writes that file while firefox.enable is set, so the
    # per-site allow lists from home/programs/firefox/permissions.nix have
    # to be repeated here or they never reach Firefox. Home Manager keeps
    # its own copy for hosts without this system file (darwin, crinum).
    firefox.policies = (import ./home/programs/firefox/permissions.nix).policies;
  };

  programs.dconf.enable = true;

  services.udisks2.enable = true;

  # colima runs a QEMU/KVM VM on Linux; grant the user access to /dev/kvm.
  users.groups.kvm = { };
  services.udev.extraRules = ''
    KERNEL=="kvm", GROUP="kvm", MODE="0660"
  '';

  environment.sessionVariables = with pkgs; {
    GTK_IM_MODULES = "fcitx";
    QT_IM_MODULES = "fcitx";
    XMODIFIERS = "@im=fcitx";
  };


  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    git
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
  #  wget
  ];

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;
  services.openssh.settings.PasswordAuthentication = false;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  nix = {
    settings = {
      experimental-features = ["nix-command" "flakes"];
    };
  };

  system.stateVersion = "25.11";
}
