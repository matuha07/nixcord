{ pkgs, lib, ... }:
{

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  environment.systemPackages = [
    pkgs.nix-output-monitor
    pkgs.nixd
    pkgs.nixfmt
    pkgs.nix-index
    pkgs.nix-tree
  ];

  programs.nh = {
    enable = true;

    clean = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
       enable = true;
       dates = "weekly";
       extraArgs = "--keep 5 --keep-since 14d";
     };
    flake =
      if pkgs.stdenv.hostPlatform.isDarwin
      then "/Users/motya/nixcord"
      else "/home/motya/nixcord";
  };

  nix.settings = {
    trusted-users = [ "root" "motya" ];

    substituters = [
      "https://nixos-cache-proxy.cofob.dev"
      "https://cache.nixos.kz"
      "https://nix-community.cachix.org"
      "https://cache.nixos.org"
    ];

    trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };
}
