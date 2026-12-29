{ config, ... }:
let
  dir = "${config.home.homeDirectory}/src/gitea/startpage";
in
{
  launchd.agents.containers-startpage.config.LimitLoadToSessionType = "Background";

  services.containerProjects.startpage = {
    envFile = "${dir}/.env";
    containers.startpage = {
      image = "startpage-startpage:latest";
      user = "\${APP_UID:-1000}:\${APP_GID:-1000}";
      ports = [
        "127.0.0.1:8888:8000"
        "10.10.0.3:8888:8000"
      ];
      volumes = [
        "${dir}/data:/app/data"
        "${dir}/config:/app/config:ro"
      ];
      extraOptions = [ "--add-host=host.docker.internal:host-gateway" ];
      environment = {
        LINKDING_URL = "\${LINKDING_URL:-http://host.docker.internal:9090}";
        LINKDING_API_TOKEN = "\${LINKDING_API_TOKEN:-}";
        RUSTXNG_SEARCH_URL = "\${RUSTXNG_SEARCH_URL:-http://localhost:8080/search}";
        RUSTXNG_LANGUAGE = "\${RUSTXNG_LANGUAGE:-ja}";
        APP_TIMEZONE = "\${APP_TIMEZONE:-Asia/Tokyo}";
        APP_DATA_DIR = "/app/data";
        RSS_FEEDS_FILE = "/app/data/feeds.json";
      };
    };
  };
}
