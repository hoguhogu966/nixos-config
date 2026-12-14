{ pkgs, ... }:
{
  # nixpkgs' anki depends on qtwebengine, which does not build on
  # aarch64-darwin (chromium's gn build invokes the raw clang++ and loses the
  # libc++ include paths), so use the brew cask there instead.
  home.packages = if pkgs.stdenv.hostPlatform.isDarwin then [ pkgs.brewCasks.anki ] else [ pkgs.anki ];
}
