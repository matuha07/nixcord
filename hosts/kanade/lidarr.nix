{lib, ...}:
{
  imports = [ ./lidarr-metadata/module.nix ];

  services.lidarr = {
    enable = true;
    openFirewall = true;
    user = "lidarr";
    group = "media";
    dataDir = "/home/media/lidarr";
  };

  systemd.services.lidarr.serviceConfig = {
    ProtectHome = lib.mkForce "tmpfs";
    BindPaths = [ "/home/media"
      "/home/motya/music-sorted" ];
  };
}
