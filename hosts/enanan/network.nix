{
  networking.firewall.trustedInterfaces = [ "virbr0" ];
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 22 ];
}
