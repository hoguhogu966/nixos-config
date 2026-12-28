{ username, ... }:
{
  networking.wg-quick.interfaces.wg0 = {
    autostart = false;
    privateKeyFile = "/Users/${username}/.config/wireguard/privatekey";
    address = [
      "10.10.0.3/32"
    ];

    peers = [
      {
        publicKey = "G4Br+O7IvmlOCQMEIBho5AxAswT3sCfn/giuIfhillQ=";
        endpoint = "192.168.0.73:51820";
        allowedIPs = [
          "10.10.0.1/32"
          "10.10.0.2/32"
          "10.10.0.4/32"
        ];
        persistentKeepalive = 25;
      }
    ];
  };
}
