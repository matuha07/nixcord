{ lib, ...}:
{
  services.navidrome = {
    enable = true;
    openFirewall = true;
    settings = {
      MusicFolder = "/home/media/music";
      ListenBrainz.BaseURL = "http://127.0.0.1:4110/apis/listenbrainz/1";
    };
    group = "media";
  };

  systemd.services.navidrome.serviceConfig = {
    ProtectHome = lib.mkForce "tmpfs";
    BindPaths = [ "/home/media/music" ];
  };
}
