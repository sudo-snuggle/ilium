{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Networking
  networking.hostName = "phoenix";
  networking.networkmanager.enable = true;

  # Time zone & locale
  time.timeZone = "Asia/Colombo";
  i18n.defaultLocale = "en_US.UTF-8";

  # XFCE Desktop + LightDM
  services.xserver.enable = true;
  services.xserver.displayManager.lightdm.enable = true;
  services.xserver.desktopManager.xfce.enable = true;

  # Sound (PipeWire)
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # User
  users.users.yasiru = {
    isNormalUser = true;
    description = "yasiru";
    extraGroups = [ "networkmanager" "wheel" ];
  };

  # SSH (for remote flake deployment / management)
  services.openssh.enable = true;

  # LocalSend (enables the package + opens port 53317 in the firewall)
  programs.localsend = {
    enable = true;
    openFirewall = true;
  };

  # Enable flakes & allow unfree packages (needed for zoom-us)
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfree = true;

  # Packages
  environment.systemPackages = with pkgs; [
    git
    neovim
    firefox
    librewolf
    zoom-us
  ];

  # Autostart Zoom & LocalSend when logging into XFCE
  environment.etc."xdg/autostart/zoom.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Zoom
    Exec=${pkgs.zoom-us}/bin/zoom-us
    Terminal=false
  '';

  environment.etc."xdg/autostart/localsend.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=LocalSend
    Exec=${pkgs.localsend}/bin/localsend_app --hidden
    Terminal=false
  '';

  # Match this to the NixOS version you originally installed
  system.stateVersion = "26.11";
}