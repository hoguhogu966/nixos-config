# linkding — bookmark manager. Secrets come from ~/src/tool/linkding/.env
# (DISCORD-less: LINKDING_SECRET etc.), passed via environmentFiles.
{ config, ... }:
{
  services.containerProjects.linkding = {

    containers.linkding = {
      image = "sissbruecker/linkding:latest";
      name = "linkding";
      restart = "unless-stopped";
      ports = [ "127.0.0.1:9090:9090" ];
      volumes = [
        "${config.home.homeDirectory}/src/tool/linkding/data:/etc/linkding/data"
      ];
      environmentFiles = [
        "${config.home.homeDirectory}/src/tool/linkding/.env"
      ];
    };
  };
}
