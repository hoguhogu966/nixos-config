# RustXNG — self-hosted metasearch engine (Rust, SearXNG-compatible).
# Runs from the published image with the Japanese-default settings layer
# from the startpage-rustxng-ja checkout. The image reads its settings
# from SEARXNG_SETTINGS_PATH=/app/settings.toml, so the file must be
# mounted there.
{ config, ... }:
{
  services.containerProjects.rustxng = {

    containers.rustxng = {
      image = "ghcr.io/sahenjp/rustxng:latest";
      name = "rustxng";
      restart = "unless-stopped";
      ports = [ "127.0.0.1:29483:29483" ];
      volumes = [
        "${config.home.homeDirectory}/src/gitea/startpage-rustxng-ja/config/rustxng-settings.toml:/app/settings.toml"
      ];
    };
  };
}
