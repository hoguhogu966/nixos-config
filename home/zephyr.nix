{ username, pkgs, ... }:
{
  imports = [
    # common
    ./programs/nixvim
    ./programs/tree
    ./programs/btop
    ./programs/ghq
    ./programs/gitea-cli
    ./programs/fzf
    ./programs/ripgrep
    ./programs/leaf
    ./programs/docker
    ./programs/colima

    # cli
    ./programs/git
    ./programs/nix-secure-enclave-key
    ./programs/opencode
    ./programs/codex
    ./programs/direnv
    ./programs/tmux
    ./programs/zsh
    ./programs/herdr
    ./programs/yazi
    ./programs/gh
    ./programs/emacs

    # utils
    ./programs/nh
    ./programs/dotfiles
    ./programs/pentect

    # zephyr-specific
    ./programs/cloudflared

    # services from ~/src/tool (see ../modules/services/README.md)
    ../modules/services
  ];

  home = {
    username = username;
    homeDirectory = "/Users/${username}";
    stateVersion = "26.05";
  };
}
