{ config, pkgs, ... }:


{
  imports = [
  ./hardware-configuration.nix
  ./boot.nix

  ../../modules/desktop/kanata.nix
  ../../modules/laptop/tlp.nix
  
  ];

  # Bootloader (UEFI)
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # LUKS encryption for root (/dev/sda7)
  boot.initrd.luks.devices."cryptroot" = {
    device = "/dev/disk/by-uuid/b6b0483d-8a2a-4a2e-a78b-340bf9330532";
  };

  networking.hostName = "achilles";
  networking.networkmanager.enable = true;

  # Time zone and locale
  time.timeZone = "Asia/Colombo";
  i18n.defaultLocale = "en_US.UTF-8";

  services.displayManager.ly.enable = true;

  hardware.bluetooth = {
  enable = true;
  powerOnBoot = true;
};


  # User account
  users.users.yasiru = {
    isNormalUser = true;
    description = "Yasiru";
    extraGroups = [ "networkmanager" "wheel" ];
  };


  nixpkgs.config.allowUnfree = false;

programs.niri.enable = true;

  environment.systemPackages = with pkgs; [
    neovim
    git
    librewolf
    vscodium
    nautilus

    python3 
    jq
  ];

environment.sessionVariables = {
  MOZ_ENABLE_WAYLAND = "1";
  NIXOS_OZONE_WL = "1";
};

virtualisation.waydroid.enable = true;
virtualisation.waydroid.package = pkgs.waydroid-nftables;

programs.kdeconnect = {
  enable = true;
  package = pkgs.valent;
};

  system.stateVersion = "26.11";
}
