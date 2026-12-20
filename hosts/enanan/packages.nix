{ inputs, pkgs, ... }:

{

  environment.systemPackages = with pkgs; [
    telegram-desktop
    discord
    inputs.helium.packages.x86_64-linux.default

    zed-editor
    ghostty
    rustup

    proton-vpn

    libreoffice-stable
    krita
    nicotine-plus
    qbittorrent
    obs-studio
    vlc

    wine64
    lutris
    heroic
    amdgpu_top
  ];

  programs.virt-manager.enable = true;
  programs.firefox.enable = true;
  programs.steam.enable = true;
  services.flatpak.enable = true;
  programs.localsend = {
    openFirewall = true;
    enable = true;
  };


}
