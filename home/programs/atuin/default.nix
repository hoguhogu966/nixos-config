{ inputs, pkgs, ... }:
{
  programs.atuin = {
    enable = true;
    enableZshIntegration = true;
    enableBashIntegration = true;
    flags = [ "--disable-up-arrow" ];

    # nixpkgs (nixos-26.05) ships atuin 18.15.2, which predates [threads].
    # Take a newer build from the nixpkgs-unstable input, the same pattern
    # used for ollama in the host entrypoints.
    package = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.atuin;

    # Threads capture runs in the atuin daemon: a systemd user unit on
    # Linux, a launchd agent on macOS.
    daemon.enable = true;

    settings = {
      # Self-hosted sync server on zephyr, exposed via tailscale serve.
      sync_address = "https://zephyr.tail32a8e5.ts.net:10002";

      # Capture AI coding agent sessions (Claude Code, Codex, opencode, ...)
      # as threads: searchable with `atuin threads`, resumable across machines
      # and synced like shell history. `capture` is the pre-18.26 name of
      # `enabled`; atuin still migrates it.
      threads = {
        capture = true;
        capture_tools = true;
      };
    };
  };
}
