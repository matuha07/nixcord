{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    fio
    iftop
    intel-gpu-tools
    sqlite
    mediainfo
    beets
  ];
}
