{ lib, pkgs, ... }:
{
  home.packages = [ pkgs.gitea-cli ];

  programs.zsh.initContent = lib.mkAfter ''
    eval "$(${pkgs.gitea-cli}/bin/gt completion zsh)"
  '';
}
