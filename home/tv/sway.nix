{ config, ... }:

let
  iconsDir = "${config.home.homeDirectory}/Downloads/icons";
  closeApp = ''[app_id="^(?!pegasus-fe).*$"] kill; [class=".*"] kill'';
in
{
  wayland.windowManager.sway = {
    enable = true;
    checkConfig = false; # Avoids build failure if wall.jpg isn't present at eval time
    extraSessionCommands = ''
      export WLR_DRM_DEVICES=/dev/dri/card1
      export WLR_DRM_NO_ATOMIC=1
      export SDL_VIDEODRIVER=wayland
      export CLUTTER_BACKEND=wayland
    '';

    config = {
      modifier = "Mod4";
      bars = [];
      output."*" = {
        bg = "${iconsDir}/wall.jpg fill #000000";
      };

      startup = [
        { command = "pegasus-fe"; }
      ];

      window.commands = [
        { criteria = { app_id = ".*"; }; command = "fullscreen enable, border none"; }
        { criteria = { class = ".*"; };  command = "fullscreen enable, border none"; }
      ];

      keybindings = {
        "Mod4+q"       = closeApp;
        "XF86HomePage" = closeApp;
        "XF86Back"     = closeApp;

        "ctrl+less"            = "exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
        "ctrl+comma"           = "exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
        "XF86AudioLowerVolume" = "exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";

        "ctrl+greater"         = "exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+";
        "ctrl+period"          = "exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+";
        "XF86AudioRaiseVolume" = "exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+";
        "XF86AudioMute"        = "exec wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
      };
    };
  };
}