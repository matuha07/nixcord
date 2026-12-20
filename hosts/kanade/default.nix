{ pkgs, ... }:
{
  boot.kernelPackages = pkgs.linuxPackages_latest;

  imports = [
    ../../modules/common
    ../../modules/nixos
    ./monitoring
    ./music
    ../../secrets/agenix-module.nix
    ./hardware-configuration.nix
    ./immich.nix
    ./caddy.nix
    ./firewall.nix
    ./qbittorrent.nix
    ./prowlarr.nix
    ./flaresolverr.nix
    ./packages.nix
    ./forgejo.nix
  ];

  networking.hostName = "kanade";

  users.users.motya = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "podman"
      "media"
    ];
    home = "/home/motya";
  };

  users.groups.media = {};

  hardware.enableRedistributableFirmware = true;
}
