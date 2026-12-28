{
  programs.ssh.extraConfig = ''
    Host zephyr-wg
      HostName 10.10.0.3
      User zephyr
    Host *
  '';

  programs.ssh.knownHosts."10.10.0.3".publicKey =
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMgNS2ISN406G9A+FoTVrPb/D8ZrCKUSfJXCQw4Xr7Mb";
}
