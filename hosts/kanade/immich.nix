{ lib, ...}:
{
  services.immich = {
    enable = true;
    port = 2386;
    mediaLocation = "/home/media/immich";
    machine-learning.enable = true;
  };

  users.users.immich = {
    extraGroups = [
      "media"
    ];
  };


  systemd.services.immich-server.serviceConfig = {
    ProtectHome = lib.mkForce "tmpfs";
    BindPaths = [ "/home/media" ];
  };

  systemd.services.immich-machine-learning.serviceConfig = {
    ProtectHome = lib.mkForce "tmpfs";
    BindPaths = [ "/home/media" ];
  };

}
