{
  networking.firewall.checkReversePath = "loose";
  networking.firewall.allowedTCPPorts = [ 80 443 ];
  networking.firewall.allowedUDPPorts = [ 16261 16262 ];
  networking.firewall.interfaces.wg0.allowedTCPPorts = [ 50300 ];

  networking.wg-quick.interfaces.wg0 = {
      configFile = "/etc/wireguard/airvpn_slskd.conf";
  };
}
