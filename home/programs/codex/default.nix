{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  codex = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.codex;
  readOpenCode = path: builtins.readFile (../opencode + path);
  deniedPaths = import ../agent-denied-paths.nix;
  isHomePath = lib.hasPrefix "~/";
  deny = path: lib.nameValuePair path "deny";
  codexDirectory =
    if config.home.preferXdgDirectories then "${config.xdg.configHome}/codex" else ".codex";
  codexConfigFile =
    if config.home.preferXdgDirectories then
      "${lib.removePrefix config.home.homeDirectory config.xdg.configHome}/codex/config.toml"
    else
      ".codex/config.toml";
  codexConfigPath =
    if config.home.preferXdgDirectories then
      "${codexDirectory}/config.toml"
    else
      "${config.home.homeDirectory}/${codexDirectory}/config.toml";
  configPython = pkgs.python3.withPackages (ps: [ ps.tomlkit ]);
  reaDirectory = "${pkgs.rea}/lib/node_modules/rea-agents";
in
{
  programs.codex = {
    enable = true;
    package = codex;

    settings = {
      approval_policy = "on-request";
      approvals_reviewer = "auto_review";
      default_permissions = "project";
      permissions.project = {
        extends = ":workspace";
        filesystem = builtins.listToAttrs (
          map (path: deny (config.home.homeDirectory + lib.removePrefix "~" path)) (
            builtins.filter isHomePath deniedPaths
          )
        ) // {
          # Keep / read-only, and allow other projects under the home directory.
          "${config.home.homeDirectory}" = "write";
          ":workspace_roots" = builtins.listToAttrs (
            map deny (builtins.filter (path: !isHomePath path) deniedPaths)
          );
        };
      };
      model_reasoning_summary = "concise";
      model_verbosity = "low";
      personality = "pragmatic";
      project_doc_fallback_filenames = [ "CLAUDE.md" ];
      web_search = "live";
      oss_provider = "lmstudio";

      mcp_servers = {
        context7.url = "https://mcp.context7.com/mcp";
      }
      // lib.optionalAttrs (pkgs ? rea) {
        rea = {
          command = "${reaDirectory}/scripts/rea.mjs";
          args = [ "mcp" ];
        };
      };
    };

    context = lib.concatStringsSep "\n\n" [
      (readOpenCode "/rules/worktree-policy.md")
      (readOpenCode "/rules/commit-convention.md")
      ''
        # Gitea

        Follow the `gt` skill whenever asked to perform operations on Gitea.
      ''
    ];

    skills = {
      gt = ../opencode/skills/gt;
      writing-style = ../opencode/skills/writing-style;
      yomiyasu = inputs.yomiyasu.outPath + "/skills/yomiyasu";
      security-audit = inputs.security-audit.outPath + "/skills/security-audit";
      css-best-practices = inputs.css-best-practices.outPath + "/skills/SKILL.md";
      web-animation-css-animations =
        inputs.css-animations.outPath
        + "/dist/plugins/web-animation-css-animations/skills/web-animation-css-animations";
      frontend-design = inputs.anthropic-skills.outPath + "/skills/frontend-design";
      skill-creator = inputs.anthropic-skills.outPath + "/skills/skill-creator";
    };
  };

  # Codex persists trust decisions and TUI settings in config.toml. Keep the
  # generated source, but install a writable copy instead of a store symlink.
  home.activation.codexConfig = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run ${configPython}/bin/python ${./sync-config.py} \
      ${config.home.file.${codexConfigFile}.source} \
      ${lib.escapeShellArg codexConfigPath}
  '';

  # The REA skill is installed by the package, so link it without reading its
  # build output during evaluation.
  home.file = {
    ${codexConfigFile}.enable = false;
  } // lib.optionalAttrs (pkgs ? rea) {
    "${codexDirectory}/skills/reverse-engineer-anything".source =
      "${reaDirectory}/skills/reverse-engineer-anything";
  };
}
