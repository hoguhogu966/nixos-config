{ pkgs, inputs, ... }:
{
  home.packages = [
    inputs.herdr.packages.${pkgs.system}.default
  ];

  programs.zsh.initContent = ''
    hwc() {
      local -a args source_args
      local arg branch checkout_path repo_root basedir

      while (( $# )); do
        arg="$1"
        shift
        case "$arg" in
          -h|--help) command herdr worktree create --help; return ;;
          -b) arg=--branch ;;
          -B) arg=--base ;;
          -p) arg=--path ;;
          -l) arg=--label ;;
          -C) arg=--cwd ;;
          -w) arg=--workspace ;;
          -f) arg=--focus ;;
        esac
        args+=("$arg")

        case "$arg" in
          --branch|--base|--path|--label|--cwd|--workspace)
            if (( $# )); then
              case "$arg" in
                --branch) branch="$1" ;;
                --path) checkout_path="$1" ;;
                --cwd|--workspace) source_args+=("$arg" "$1") ;;
              esac
              args+=("$1")
              shift
            fi
            ;;
          --branch=*) branch="''${arg#*=}" ;;
          --path=*) checkout_path="''${arg#*=}" ;;
          --cwd=*|--workspace=*) source_args+=("$arg") ;;
        esac
      done

      if [[ -z "$checkout_path" ]]; then
        if [[ -z "$branch" ]]; then
          print -u2 'Usage: hwc -b <branch> [-B <base>] [-f]'
          return 1
        fi

        repo_root=$(command herdr worktree list "''${source_args[@]}" |
          ${pkgs.jq}/bin/jq -er '.result.source.repo_root') || return 1
        basedir=$(git -C "$repo_root" config --path --get wt.basedir) || return 1
        basedir="''${basedir//\{gitroot\}/''${repo_root:t}}"
        [[ "$basedir" = /* ]] || basedir="$repo_root/$basedir"
        args+=(--path "$basedir/$branch")
      fi

      command herdr worktree create "''${args[@]}"
    }
  '';

  xdg.configFile."herdr/config.toml".source = (pkgs.formats.toml { }).generate "config.toml" {
    onboarding = false;
    terminal = {
      default_shell = "zsh";
      new_cwd = "follow";
      shell_mode = "auto";
    };
    theme = {
      name = "kanagawa";
      dark_name = "kanagawa";
      custom = {
        panel_bg = "transparent";
      };
    };
    ui = {
      sidebar_width = 32;
      sound = {
        enabled = true;
      };
    };
    keys = {
      prefix = "ctrl+g";
    };
    experimental = {
      kitty_graphics = true;
    };
  };
}
