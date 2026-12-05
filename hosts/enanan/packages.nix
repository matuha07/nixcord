{ inputs, pkgs, ... }:

let
  stable = import inputs.nixpkgs-stable {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };
in
{

  environment.systemPackages = with pkgs; [
    telegram-desktop
    stable.discord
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

    file
    pciutils
    usbutils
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
