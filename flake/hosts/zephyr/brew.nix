{
  homebrew = {
    enable = true;
    casks = [
      "tailscale-app"
      "appcleaner"
    ];
    onActivation = {
      autoUpdate = false;
    };
  };
}
