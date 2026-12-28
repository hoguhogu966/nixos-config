{ config, pkgs, ... }:
let
  home = config.home.homeDirectory;
  start = pkgs.writeShellScript "start-fuka" ''
    set -eu
    umask 077
    ${pkgs.coreutils}/bin/mkdir -p "${home}/.local/share/fuka"
    exec ${pkgs.nodejs_24}/bin/node "${home}/src/tool/fuka/server.mjs"
  '';
in
{
  launchd.agents.fuka = {
    enable = true;
    config = {
      ProgramArguments = [ "${start}" ];
      EnvironmentVariables = {
        HOST = "127.0.0.1";
        PORT = "50321";
        DB = "${home}/.local/share/fuka/letters.sqlite";
      };
      LimitLoadToSessionType = "Background";
      RunAtLoad = true;
      KeepAlive = true;
      StandardOutPath = "${home}/Library/Logs/fuka.log";
      StandardErrorPath = "${home}/Library/Logs/fuka.err.log";
    };
  };
}
