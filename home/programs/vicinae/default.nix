{ config, pkgs, ... }:
let
  quickPost = destination: title: keywords: {
    executable = true;
    text = ''
      #!${pkgs.python3}/bin/python3
      # @vicinae.schemaVersion 1
      # @vicinae.title ${title}
      # @vicinae.mode compact
      # @vicinae.keywords ${builtins.toJSON keywords}
      # @vicinae.argument1 {"type":"text","placeholder":"本文"}

      ${builtins.readFile ./quick-post.py}

      WEBHOOK = Path(${builtins.toJSON config.xdg.configHome}) / "vicinae/discord-webhook"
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
    "vicinae/scripts/quick-discord.py" = quickPost "discord" "独り言を Discord に投稿" [ "discord" "post" ];
    "vicinae/scripts/quick-clipboard.py" = quickPost "clipboard" "独り言をコピー" [ "copy" "clipboard" ];
  };
}
