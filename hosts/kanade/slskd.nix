{ lib, config, ...}:
{
  services.slskd = {
    enable = true;
    openFirewall = true;
    user = "slskd";
    group = "media";
    environmentFile = config.age.secrets.slskd.path;
    settings = {
      shares.directories = [
        "/home/media/music"
        "/home/motya/music-sorted"
      ];
      directories = {
        downloads = "/home/media/downloads";
        incomplete = "/home/media/incomplete-downloads";
      };
    };
  };

  systemd.services.slskd.serviceConfig = {
    ProtectHome = lib.mkForce "tmpfs";
    UMask = "0002";
    BindPaths = [ "/home/media" "/home/motya/music-sorted" ];
  };

  systemd.tmpfiles.rules = [
      "d /home/media 2775 root media -"
      "d /home/media/downloads 2775 slskd media -"
      "d /home/media/incomplete-downloads 2775 slskd media -"
      "d /home/media/music 2775 lidarr media -"
    ];
}
