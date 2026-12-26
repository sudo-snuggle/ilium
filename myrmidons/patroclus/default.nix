{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix

    ../../modules/server/lidoff.nix
    ../../modules/desktop/autologin.nix
    ../../modules/server/dashboard.nix
    ../../modules/server/ip.nix
    ../../modules/server/docker.nix



  ];

    boot.kernelParams = [
    "consoleblank=60"             # Turns off screen after 60s of inactivity
    "button.lid_init_state=open"  # Ignores lid close state on startup
    "video=eDP-1:d"
    "video=HDMI-A-1:1920x1080@60"
  ];

  # Bootloader (adjust if the server uses legacy BIOS/GRUB instead)
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "patroclus";
  networking.networkmanager.enable = true;

  # Time zone & locale
  time.timeZone = "Asia/Colombo";
  i18n.defaultLocale = "en_US.UTF-8";

  # Sway (minimal Wayland compositor)
  programs.sway = {
    enable = true;
  };

  # Basic graphics/dbus support for Sway
  security.polkit.enable = true;
  services.dbus.enable = true;

  # SSH (ready for nixos-anywhere and post-install access)
  services.openssh = {
    enable = true;
 
  };

  # User account
  users.users.yasiru = {
    isNormalUser = true;
    description = "Yasiru";
    extraGroups = [ "networkmanager" "wheel" ];
  };


  # Minimal base packages
  environment.systemPackages = with pkgs; [
    git
    neovim
    htop
    curl
    wget
   python3 

  ];



environment.sessionVariables = {
  MOZ_ENABLE_WAYLAND = "1";
  NIXOS_OZONE_WL = "1";
};

virtualisation.waydroid.enable = true;
virtualisation.waydroid.package = pkgs.waydroid-nftables;


  # Enable flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  system.stateVersion = "26.11";
}
