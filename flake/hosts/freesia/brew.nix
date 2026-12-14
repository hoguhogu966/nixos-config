{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
    };
    casks = [
      # Version-pinned cask from the local tap (see flake/hosts/freesia/homebrew-tap).
      "siokonbu966/casks/karabiner-elements-16-3"
    ];
  };
}
