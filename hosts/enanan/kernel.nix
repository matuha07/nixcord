{ pkgs, lib, ... }:
let
  eacKernelPackages = pkgs.linuxPackages_cachyos-eac-bin.extend (
    final: prev: {
      kernel = prev.kernel.overrideAttrs (old: {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [
          pkgs.kmod
        ];

        postInstall = (old.postInstall or "") + ''
          depmod -b "$out" -a ${lib.escapeShellArg prev.kernel.modDirVersion}
        '';
      });
    }
  );
in
{
  boot.kernelParams = [
    "quiet"
    "splash"
  ];

  boot.kernelPackages = pkgs.linuxPackages_cachyos;

  chaotic.cachyos-eac.enable = true;

  # ts is ai-generated because there is some conflict between systemd from nixpkgs and chaotic-nyx

  systemd.package = lib.mkForce (
    pkgs.systemd_cachyos-eac.overrideAttrs (old: {
      patches = builtins.filter (
        patch: builtins.baseNameOf (toString patch) != "0003-add-rootprefix-to-lookup-dir-paths.patch"
      ) (old.patches or [ ]);
    })
  );

  specialisation.eac.configuration = {
    boot.kernelPackages = lib.mkForce eacKernelPackages;
  };

  boot.loader.systemd-boot.extraInstallCommands = ''
    for kernel in /boot/EFI/nixos/*-bzImage.efi; do
      [ -f "$kernel" ] || continue

      case "$kernel" in
        *cachyos-eac*)
          continue
          ;;
      esac

      ${pkgs.sbctl}/bin/sbctl sign "$kernel"
    done
  '';

  boot.plymouth.enable = true;
}
