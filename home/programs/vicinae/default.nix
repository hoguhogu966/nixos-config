{ config, pkgs, ... }:
let
  quickPost = destination: webhook: title: keywords: {
    executable = true;
    text = ''
      #!${pkgs.python3}/bin/python3
      # @vicinae.schemaVersion 1
      # @vicinae.title ${title}
      # @vicinae.mode compact
      # @vicinae.keywords ${builtins.toJSON keywords}
      # @vicinae.argument1 {"type":"text","placeholder":"本文"}

      ${builtins.readFile ./quick-post.py}

      WEBHOOK = Path(${builtins.toJSON config.xdg.configHome}) / "vicinae/${webhook}"
      WL_COPY = "${pkgs.wl-clipboard}/bin/wl-copy"
      main("${destination}")
    '';
  };
in
{
  programs.vicinae = {
    enable = true;
    systemd.enable = true;
  };

  xdg.dataFile = {
    "vicinae/scripts/quick-discord.py" = quickPost "discord" "discord-webhook" "独り言を Discord (cro) に投稿" [ "discord" "post" ];
    "vicinae/scripts/quick-discord-2.py" = quickPost "discord" "discord-webhook-2" "独り言を Discord (sio) に投稿" [ "discord2" "sio" ];
    "vicinae/scripts/quick-clipboard.py" = quickPost "clipboard" "" "独り言をコピー" [ "copy" "clipboard" ];
  };
}
