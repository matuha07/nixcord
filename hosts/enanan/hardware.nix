{
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  zramSwap = {
    enable = true;
    memoryPercent = 50;
    algorithm = "zstd";
    priority = 100;
  };

  fileSystems."/mnt/storage" = {
    device = "/dev/disk/by-id/ata-ST1000DM014-2UB10D_ZFL8577A-part1";
    fsType = "ext4";
    options = [ "noatime" ];
  };

  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
    fileSystems = [ "/" ];
  };

  fileSystems."/persist".neededForBoot = true;

  services.fstrim.enable = true;

  systemd.oomd.enable = true;

  services.fwupd.enable = true;

  hardware.enableRedistributableFirmware = true;

  hardware.bluetooth.enable = true;
}
