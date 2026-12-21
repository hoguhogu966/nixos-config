{ pkgs, lib, username, isCI ? false, ... }:
{
  imports = [
    # cli
    ./programs/proton-pass-cli
    ./programs/git
    ./programs/nixvim
    ./programs/nh
    ./programs/tree
    ./programs/btop
    ./programs/ghq
    ./programs/gitea-cli
    ./programs/fzf
    ./programs/ripgrep
    ./programs/ollama
    ./programs/opencode
    ./programs/direnv
    ./programs/zsh
    ./programs/atuin
    ./programs/herdr
    ./programs/pentect
    ./programs/yazi
    ./programs/gh
    ./programs/emacs
    ./programs/bat
    ./programs/leaf
    ./programs/nb
    ./programs/wl-clipboard
    ./programs/rea
    ./programs/codex

    # gui
    ./programs/proton-pass
    ./programs/fuzzel
    ./programs/vicinae
    ./programs/obs
    ./programs/ghostty
    ./programs/herdr-app
    ./programs/noctalia
    ./programs/vesktop
    ./programs/vlc
    ./programs/kopuz
    ./programs/tigervnc
    ./programs/google-chrome
    ./programs/firefox
    ./programs/zed-editor
    ./programs/vscodium
    ./programs/osu-lazer
    ./programs/prismlauncher
    ./programs/gimp
    ./programs/nautilus # GNOME file manager
    ./programs/signal-desktop
    ./programs/zotero
    ./programs/anki

    # utils
    ./programs/fontconfig
    ./programs/gtk
    ./programs/udisk
    ./programs/dotfiles
    ./programs/nil # nix language server
    ./programs/gnumake
    ./programs/usbutils
    ./programs/easyeffect
    ./programs/pandoc
    ./programs/wayvr
    ./programs/w3m
    ./programs/chawan

    # wm
    ./programs/swayidle
    ./programs/swaylock
    ./programs/niri

    # containers
    ./programs/docker

    # saffron-specific
    ./programs/pipewire
    ./programs/wireplumber
    ./programs/wireplumber/dell-display.nix
    ./programs/playerctl
    ./programs/xremap
    ./programs/brightnessctl
    ./programs/ddcutil
    ./programs/pavucontrol

    # tools
    ./tools/cursor
    ./tools/default-app
  ]
  ++ lib.optionals (!isCI) [
    ./programs/cisco-packet-tracer
  ];

  home = {
    username = username;
    homeDirectory = "/home/${username}";
    stateVersion = "25.05";
  };
  programs.home-manager.enable = true;
}
