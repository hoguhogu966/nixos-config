{ config, pkgs, lib, ... }:
{
  # linux: run `ollama serve` as a systemd user service (started at login).
  # darwin: the same module runs it as a launchd user agent at login.
  services.ollama = {
    enable = true;
    # Only the server needs these, so pass them to the service directly
    # instead of putting them in the global session environment.
    environmentVariables = {
      OLLAMA_ORIGINS = "chrome-extension://*,moz-extension://*";
    };
  };

  # The upstream module only restarts on crash, so start it at load and log
  # to ~/Library/Logs/ollama.log to make failures debuggable.
  launchd.agents.ollama.config = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    RunAtLoad = true;
    StandardOutPath = "${config.home.homeDirectory}/Library/Logs/ollama.log";
    StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/ollama.log";
  };
}
