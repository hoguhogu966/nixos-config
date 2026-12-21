# Samba — SMB file server (share root: ~/src/tool/samba/data). Also
# mounted read-only by the Jellyfin container.
{ config, ... }:
{
  services.containerProjects.samba = {

    containers.samba = {
      image = "ghcr.io/ensody/samba:latest";
      name = "samba";
      restart = "unless-stopped";
      ports = [ "445:445" ];
      volumes = [
        "${config.home.homeDirectory}/src/tool/samba/data:/data/share"
        "${config.home.homeDirectory}/src/tool/samba/conf:/conf"
        "${config.home.homeDirectory}/src/tool/samba/state:/var/lib/samba"
      ];
    };
  };
}
