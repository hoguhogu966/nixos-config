{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) types mkOption;
  option = type: default: mkOption { inherit type default; };
  strings = option (types.listOf types.str) [ ];
  container = types.submodule {
    options = {
      image = mkOption { type = types.str; };
      name = option (types.nullOr types.str) null;
      restart = option (types.enum [
        "always"
        "unless-stopped"
        "no"
      ]) "unless-stopped";
      user = option (types.nullOr types.str) null;
      ports = strings;
      volumes = strings;
      command = strings;
      environmentFiles = strings;
      environment = option (types.attrsOf types.str) { };
      extraOptions = strings;
      dependsOn = strings;
      waitHealthy = strings;
      healthcheck = option (types.attrsOf types.str) { };
    };
  };
  project = types.submodule {
    options = {
      network = option types.str "default";
      envFile = option (types.nullOr types.str) null;
      preDirs = strings;
      containers = mkOption { type = types.attrsOf container; };
    };
  };
  python = pkgs.python3.withPackages (ps: [ ps.python-dotenv ]);
  agent =
    name: spec:
    let
      log = "${config.home.homeDirectory}/Library/Logs/containers-${name}";
      manifest = pkgs.writeText "${name}.json" (builtins.toJSON spec);
    in
    lib.nameValuePair "containers-${name}" {
      enable = true;
      config = {
        ProgramArguments = [
          "${python}/bin/python3"
          "${./containers.py}"
          "${pkgs.docker-client}/bin/docker"
          name
          "${manifest}"
        ];
        RunAtLoad = true;
        StartInterval = 1800;
        StandardOutPath = "${log}.log";
        StandardErrorPath = "${log}.err.log";
      };
    };
in
{
  options.services.containerProjects = option (types.attrsOf project) { };
  config.launchd.agents = lib.mapAttrs' agent config.services.containerProjects;
}
