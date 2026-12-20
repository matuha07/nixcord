{
  networking.firewall.checkReversePath = "loose";

  networking.firewall.allowedTCPPorts = [ 80 443 ];
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 22 ];
  networking.firewall.interfaces.enp3s0.allowedTCPPorts = [ 22 ];

  networking.firewall.interfaces.wg1.allowedTCPPorts = [ 50300 ];
  networking.firewall.interfaces.wg2.allowedTCPPorts = [ 3001 4110 ];

  networking.wg-quick.interfaces.wg1 = {
      configFile = "/etc/wireguard/airvpn_slskd.conf";
  };

  networking.wg-quick.interfaces.wg2 = {
    configFile = "/etc/wireguard/wg_git.conf";
  };

  services.zapret = {
      enable = true;
      whitelist = [
        "archive.org"
      ];
      params = [
        "--dpi-desync-any-protocol=1"
        "--dpi-desync=disorder"
        "--dpi-desync-ttl=1"
        "--dpi-desync-autottl=2"
        "--dpi-desync-repeats=2"
      ];
    };
}
