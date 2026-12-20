{ config, lib, pkgs, ... }:

{
  boot.loader.timeout = 5;

  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 5;
    editor = false;

    extraEntries = {
      "10-macos.conf" = ''
        title macos
        sort-key 10-macos
        efi /EFI/OC/OpenCore.efi
      '';

      "30-cachyos.conf" = ''
        title cachyos
        sort-key 30-cachyos
        efi /EFI/cachyos/grubx64.efi
      '';
    };
  };

  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelParams = [
    "quiet"
    "loglevel=3"
    "systemd.show_status=auto"
    "8250.nr_uarts=0"
  ];

  systemd.services.NetworkManager-wait-online.enable = false;
  networking.firewall.allowPing = true;
}
