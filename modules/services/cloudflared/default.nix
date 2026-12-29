{ pkgs, username, ... }:
let
  # zephyr: using its UUID avoids a name lookup with the user's cert.pem.
  tunnelId = "1d337f2e-d39d-4a70-951d-6a0072de28e8";
  credentials = "/etc/cloudflared/${tunnelId}.json";
in
{
  # Bootstrap once from the existing local credentials, outside the Nix store.
  system.activationScripts.preActivation.text = ''
    if [ ! -e "${credentials}" ]; then
      (
        set -eo pipefail
        tmp=$(mktemp /etc/cloudflared/.penpot.XXXXXXXX)
        trap 'rm -f "$tmp"' EXIT
        /usr/bin/sudo -u "${username}" /bin/cat "/Users/${username}/.cloudflared/${tunnelId}.json" | /usr/bin/tee "$tmp" >/dev/null
        ${pkgs.jq}/bin/jq -e '.TunnelID == "${tunnelId}" and (.TunnelSecret | length > 0)' "$tmp" >/dev/null
        mv "$tmp" "${credentials}"
      )
    fi
  '';

  launchd.daemons.cloudflared.serviceConfig = {
    Label = "com.cloudflare.cloudflared";
    # launchd can start before the Nix volume is mounted. Launch a macOS
    # executable first so launchd can supervise the job even during early boot.
    ProgramArguments = [
      "/bin/sh"
      "-c"
      ''/bin/wait4path "$1" && exec "$@"''
      "cloudflared"
      "${pkgs.cloudflared}/bin/cloudflared"
      "tunnel"
      "--config"
      (toString (pkgs.writeText "cloudflared.yml" (builtins.readFile ./ingress.yml)))
      "--credentials-file"
      credentials
      "run"
      tunnelId
    ];
    RunAtLoad = true;
    KeepAlive = true;
    ThrottleInterval = 30;
    StandardOutPath = "/Library/Logs/com.cloudflare.cloudflared.out.log";
    StandardErrorPath = "/Library/Logs/com.cloudflare.cloudflared.err.log";
  };
}
