{ username, ... }:
{
  imports = [
    # cli
    ./programs/git
    ./programs/nix-secure-enclave-key
    ./programs/nixvim
    ./programs/opencode
    ./programs/codex
    ./programs/zsh
    ./programs/atuin
    ./programs/herdr
    ./programs/yazi
    ./programs/gh
    ./programs/tree
    ./programs/btop
    ./programs/ghq
    ./programs/gitea-cli
    ./programs/fzf
    ./programs/ripgrep
    ./programs/leaf
    ./programs/emacs
    ./programs/nb
    ./programs/direnv
    ./programs/rea
    ./programs/ollama
    ./programs/bat
    ./programs/w3m
    ./programs/chawan
    ./programs/ffmpeg

    # gui
    ./programs/brew/codex-app
    ./programs/appcleaner
    ./programs/plamonic
    ./programs/brew/ghostty
    ./programs/karabiner-elements
    ./programs/ghostty/config.nix
    ./programs/tailscale-gui
    ./programs/appcleaner
    ./programs/brew/obs
    ./programs/kopuz
    ./programs/brew/whatcable
    ./programs/firefox
    ./programs/google-chrome
    ./programs/brew/discord
    ./programs/slack
    ./programs/signal-desktop
    ./programs/zotero
    ./programs/vscodium
    ./programs/anki
    ./programs/brew/keycastr
    ./programs/slack

    # utils
    ./programs/nh
    ./programs/dotfiles
    ./programs/pentect

    # wm
    ./programs/omniwm

    # vm
    ./programs/docker
    ./programs/colima
  ];

  # Install OmniWM as an app only; do not start it automatically at login.
  programs.omniwm = {
    enable = true;
    launchd.enable = false;
  };

  home = {
    username = username;
    homeDirectory = "/Users/${username}";
    stateVersion = "26.05";
  };
}
