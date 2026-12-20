{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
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
    wrapperFeatures.gtk = true;
    extraPackages = with pkgs; [
      foot      # lightweight Wayland terminal
      fuzzel    # lightweight app launcher
      swaylock
      swayidle
      wl-clipboard
    ];
  };

  # Basic graphics/dbus support for Sway
  security.polkit.enable = true;
  services.dbus.enable = true;

  # SSH (ready for nixos-anywhere and post-install access)
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "prohibit-password";
      PasswordAuthentication = false;
    };
  };

  # Users
  users.users.yasiru = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "video" "input" ];
    openssh.authorizedKeys.keys = [
      ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIL4iR8FDkF3jfuFvWNnndwbXIhcIjOCAZoLX5AUxPKjM yasiru@achilles


    ];
  };

  users.users.root.openssh.authorizedKeys.keys = [
    ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIL4iR8FDkF3jfuFvWNnndwbXIhcIjOCAZoLX5AUxPKjM yasiru@achilles


  ];

  # Minimal base packages
  environment.systemPackages = with pkgs; [
    git
    neovim
    htop
    curl
    wget
  ];

  # Enable flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  system.stateVersion = "26.05";
}
