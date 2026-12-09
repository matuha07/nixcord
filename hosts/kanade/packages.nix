{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    cloudflare-warp

    fio
    iftop
    intel-gpu-tools
    sqlite
    mediainfo
    beets
  ];
}
