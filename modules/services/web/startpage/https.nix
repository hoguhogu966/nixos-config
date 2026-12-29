{ pkgs, lib, ... }:
let
  domain = "startpage.siokon.net";
  state = "/var/lib/startpage-acme";
  cert = "${state}/certificates/${domain}";
  token = "/etc/startpage/cloudflare-token";
  caddyfile = pkgs.writeText "Caddyfile" ''
    {
      admin off
      auto_https off
      servers {
        protocols h1 h2
      }
    }
    https://${domain} {
      bind 10.10.0.3
      tls ${cert}.crt ${cert}.key
      reverse_proxy 127.0.0.1:8888
    }
  '';
  proxy = pkgs.writeShellScript "startpage-https" ''
    set -eu
    while [ ! -s ${cert}.crt ] || [ ! -s ${cert}.key ]; do
      /bin/sleep 30
    done
    exec ${pkgs.caddy}/bin/caddy run --config ${caddyfile} --adapter caddyfile
  '';
  issue = pkgs.writeShellScript "startpage-acme" ''
    set -eu
    umask 077
    [ -s ${token} ] || exit 0
    export CF_DNS_API_TOKEN_FILE=${token}
    exec ${pkgs.lego}/bin/lego run --accept-tos --account-id startpage \
      --server https://acme-v02.api.letsencrypt.org/directory \
      --path ${state} --domains ${domain} --dns cloudflare \
      --deploy-hook '/bin/launchctl kickstart -k system/local.zephyr.startpage-https'
  '';
in
{
  system.activationScripts.postActivation.text = lib.mkAfter ''
    /usr/libexec/ApplicationFirewall/socketfilterfw --add ${pkgs.caddy}/bin/caddy
    /usr/libexec/ApplicationFirewall/socketfilterfw --unblockapp ${pkgs.caddy}/bin/caddy
  '';

  launchd.daemons.startpage-https.serviceConfig = {
    Label = "local.zephyr.startpage-https";
    EnvironmentVariables.HOME = "${state}";
    ProgramArguments = [ "${proxy}" ];
    KeepAlive = true;
    ThrottleInterval = 30;
    StandardErrorPath = "/var/log/startpage-https.log";
  };

  launchd.daemons.startpage-acme.serviceConfig = {
    Label = "local.zephyr.startpage-acme";
    ProgramArguments = [ "${issue}" ];
    RunAtLoad = true;
    StartInterval = 43200;
    StandardErrorPath = "/var/log/startpage-acme.log";
  };
}
