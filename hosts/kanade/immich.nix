{ lib, ...}:
{
  services.immich = {
    enable = true;
    port = 2386;
    host = "127.0.0.1";
    mediaLocation = "/home/media/immich";
    machine-learning.enable = false;
  };

  users.users.immich = {
    extraGroups = [
      "media"
    ];
  };


  systemd.services.immich-server.serviceConfig = {
    ProtectHome = lib.mkForce "tmpfs";
    BindPaths = [ "/home/media/immich" ];
  };
}
