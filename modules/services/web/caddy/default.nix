{ pkgs, lib, ... }:
let
  server_ip = "10.10.0.3";
  startpage_domain = "startpage.siokon.net";
  vikunja_domain = "vikunja.siokon.net";
  state = "/var/lib/startpage-acme";
  cert = "${state}/certificates/${startpage_domain}";
  token = "/etc/startpage/cloudflare-token";
  caddyfile = pkgs.writeText "Caddyfile" ''
    {
      admin off
      auto_https off
      servers {
        protocols h1 h2
      }
    }
    https://${startpage_domain} {
      bind ${server_ip}
      tls ${cert}.crt ${cert}.key
      reverse_proxy 127.0.0.1:8888
    }
    https://${vikunja_domain} {
      bind ${server_ip}
      tls ${cert}.crt ${cert}.key
      reverse_proxy 127.0.0.1:10000
    }
  '';
  proxy = pkgs.writeShellScript "caddy-https" ''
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
      --path ${state} \
      --domains ${startpage_domain} \
      --domains ${vikunja_domain} \
      --force-cert-domains \
      --dns cloudflare \
      --deploy-hook '/bin/launchctl kickstart -k system/local.zephyr.caddy-https'
  '';
in
{
  system.activationScripts.postActivation.text = lib.mkAfter ''
    /usr/libexec/ApplicationFirewall/socketfilterfw --add ${pkgs.caddy}/bin/caddy
    /usr/libexec/ApplicationFirewall/socketfilterfw --unblockapp ${pkgs.caddy}/bin/caddy
  '';

  launchd.daemons.caddy-https.serviceConfig = {
    Label = "local.zephyr.caddy-https";
    EnvironmentVariables.HOME = "${state}";
    ProgramArguments = [ "${proxy}" ];
    KeepAlive = true;
    ThrottleInterval = 30;
    StandardErrorPath = "/var/log/caddy-https.log";
  };

  launchd.daemons.caddy-acme.serviceConfig = {
    Label = "local.zephyr.caddy-acme";
    ProgramArguments = [ "${issue}" ];
    RunAtLoad = true;
    StartInterval = 43200;
    StandardErrorPath = "/var/log/caddy-acme.log";
  };
}
