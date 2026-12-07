
{ config, pkgs, lib, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # =============== SYSTEM ===============

  networking.hostName = "diomedes";
  networking.networkmanager.enable = true;

  time.timeZone = "Asia/Colombo";

  i18n.defaultLocale = "en_US.UTF-8";

  # =============== BOOT ===============

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # =============== USERS ===============

  users.users.yasiru = {
    isNormalUser = true;
    description = "Yasiru";
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "audio"
    ];
  };

  # =============== NIX ===============

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    auto-optimise-store = true;
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # =============== SWAY ===============

  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
  };

  security.polkit.enable = true;

  # =============== AUDIO ===============

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  security.rtkit.enable = true;

  # =============== DESKTOP PORTALS ===============

  xdg.portal = {
    enable = true;

    extraPortals = with pkgs; [
      xdg-desktop-portal-wlr
      xdg-desktop-portal-gtk
    ];
  };

  # =============== APPLICATIONS ===============

  programs.firefox.enable = true;

  environment.systemPackages = with pkgs; [
    # Terminal
    foot

    # Desktop utilities
    waybar
    mako
    wofi

    # Wayland utilities
    wl-clipboard
    grim
    slurp
    swaylock
    swayidle

    # File management
    file-roller
    thunar

  ];

  # =============== SERVICES ===============

  services.dbus.enable = true;
  services.openssh.enable = true;

  # =============== ENVIRONMENT ===============

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
  };

  # =============== STATE VERSION ===============

  system.stateVersion = "26.05";
}
