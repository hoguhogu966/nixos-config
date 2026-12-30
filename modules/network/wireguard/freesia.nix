{ username, ... }:
{
  system.activationScripts.postActivation.text = ''
    if ! /usr/bin/grep -Eq '^[[:space:]]*10[.]10[.]0[.]3[[:space:]]+startpage[.]siokon[.]net([[:space:]]|$)' /etc/hosts; then
      printf '\n10.10.0.3 startpage.siokon.net\n' >> /etc/hosts
    fi
  '';

  networking.wg-quick.interfaces.wg0 = {
    autostart = true;
    privateKeyFile = "/Users/${username}/.config/wireguard/privatekey";
    address = [
      "10.10.0.4/32"
    ];

    peers = [
      {
        publicKey = "G4Br+O7IvmlOCQMEIBho5AxAswT3sCfn/giuIfhillQ=";
        endpoint = "vpn.siokon.net:51820";
        allowedIPs = [
          "10.10.0.1/32"
          "10.10.0.3/32"
        ];
        persistentKeepalive = 25;
      }
    ];
  };
}
