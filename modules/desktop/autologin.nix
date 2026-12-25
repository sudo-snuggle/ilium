{ pkgs, ... }:

{
  # Required for swaybg + Sway to work cleanly without a full DM
  environment.systemPackages = with pkgs; [ swaybg ];

  # Auto-login yasiru on tty1
  services.getty.autologinUser = "yasiru";

  # Start Sway automatically on tty1 login (and skip on SSH/other TTYs)
  programs.bash.loginShellInit = ''
    if [ -z "''${WAYLAND_DISPLAY:-}" ] && [ "''${XDG_VTNR:-}" = "1" ]; then
      exec sway
    fi
  '';
}