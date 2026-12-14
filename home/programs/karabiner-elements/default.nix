{ ... }:
{
  # Karabiner-Elements is installed as a pinned nix-darwin Homebrew cask
  # (see flake/hosts/freesia/brew.nix). Disable Sparkle's automatic update checks so the
  # app does not update itself past the pinned version.
  targets.darwin.defaults."org.pqrs.Karabiner-Updater" = {
    SUEnableAutomaticChecks = false;
  };
}
