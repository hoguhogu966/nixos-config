# RustXNG — self-hosted metasearch engine (Rust, SearXNG-compatible).
# Keep the Japanese search defaults when running the upstream image.
{ config, ... }:
{
  services.containerProjects.rustxng = {

    containers.rustxng = {
      image = "ghcr.io/rustxng/rustxng:latest";
      name = "rustxng";
      command = [ "--config" "/app/settings.toml" "--bind" "0.0.0.0" "--port" "29483" ];
      restart = "unless-stopped";
      ports = [ "127.0.0.1:29483:29483" ];
      volumes = [
        "${config.home.homeDirectory}/src/gitea/startpage-rustxng-ja/config/rustxng-settings.toml:/app/settings.toml"
      ];
    };
  };
}
