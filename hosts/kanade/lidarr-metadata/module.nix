# Import from the kanade NixOS flake only after the runtime pilot.
{ pkgs, config, ... }:
let
  lidarr = config.services.lidarr.package;
  api = import ./package.nix { inherit pkgs lidarr; };
in {
  systemd.services.lidarr.serviceConfig.BindReadOnlyPaths =
    map (ext: "${api}/Lidarr.Api.V1.${ext}:${lidarr}/lib/lidarr/bin/Lidarr.Api.V1.${ext}") [ "dll" "pdb" ];
}
