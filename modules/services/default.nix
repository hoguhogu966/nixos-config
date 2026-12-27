# Tool services managed from ~/src/tool — grouped by genre:
#   web/       self-hosted web apps (fuka, gitea, linkding, penpot, pydio, startpage, vikunja)
#   media/     media servers (jellyfin)
#   files/     file transfer and sharing (samba)
#   research/  knowledge bases and search (altero, rustxng)
#   dev/       bots and helper tools (color-dis-bot)
#
# Each service is listed individually here, so enabling/disabling one is
# a single-line change. These are Home Manager / darwin modules
# (launchd.agents); they are only imported by hosts that actually run
# the services (currently darwin zephyr, via home/zephyr.nix).
#
# Exception: dev/color-dis-bot pulls a flake input from a local path
# (flake.nix: path:/Users/zephyr/...), so it is only imported when that
# checkout exists. Without the guard, evaluating zephyr on any other
# machine (or in CI) fails on the missing input.
{ lib, ... }:
{
  imports = [
    # shared helpers
    ./lib/containers.nix
    ./lib/port-watchdog

    # web
    ./web/fuka
    ./web/gitea
    ./web/linkding
    ./web/penpot
    ./web/startpage
    ./web/vikunja

    # media
    ./media/jellyfin

    # files
    ./files/samba

    # research
    ./research/altero
    ./research/rustxng
  ]
  # dev: only when the local checkout the flake input points at exists
  ++ lib.optional (builtins.pathExists "/Users/zephyr/src/tool/color_dis_bot") ./dev/color-dis-bot;
}
