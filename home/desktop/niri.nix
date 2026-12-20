{ config, pkgs, inputs, ... }:

{
  imports = [
    inputs.dms.homeModules.dank-material-shell
  ];

  home.packages = with pkgs; [
    alacritty
    wl-clipboard
    grim
    slurp
  ];

  programs.dank-material-shell = {
    enable = true;
    systemd.enable = true;
    enableSystemMonitoring = true;
    enableVPN = true;
    enableDynamicTheming = true;
    enableAudioWavelength = true;
    enableCalendarEvents = true;
  };

  xdg.configFile."niri/config.kdl".text = ''
    // --- Appearance & Gaps ---
    layout {
      gaps 6
      border {
        on
        width 2
        active-color "#89b4fa"
        inactive-color "#313244"
      }
      struts {
        left 4
        right 4
        top 4
        bottom 4
      }
    }

    // --- Keyboard ---
    input {
      keyboard {
        xkb {
          layout "us"
        }
      }
    }

    // --- Autostart DMS ---
    spawn-at-startup "dms" "run"

    // --- Keybindings ---
    binds {
      // macOS-style (physical Left Alt -> Ctrl via Kanata)
      Ctrl+Return { spawn "alacritty"; }
      Ctrl+Space { spawn "dms" "ipc" "call" "spotlight" "toggle"; }
      Ctrl+Comma { spawn "dms" "ipc" "call" "settings" "toggle"; }
      Ctrl+M { spawn "dms" "ipc" "call" "processlist" "toggle"; }
      Ctrl+Q { close-window; }

      // Kept on SUPER so normal Ctrl+V paste still works in apps
      Mod+V { spawn "dms" "ipc" "call" "clipboard" "toggle"; }

      // Screenshots (macOS-style + Print Screen custom region to clipboard)
      Print { spawn "sh" "-c" "grim -g \"$(slurp)\" - | wl-copy"; }
      Ctrl+Shift+3 { screenshot-screen; }
      Ctrl+Shift+4 { screenshot; }
      Ctrl+Shift+5 { screenshot-window; }

      // Window cycling & actions
      Alt+Tab { focus-column-right; }
      Mod+F { fullscreen-window; }
      Mod+Shift+F { toggle-window-floating; }

      // Focus & move (Vim keys)
      Mod+H { focus-column-left; }
      Mod+L { focus-column-right; }
      Mod+K { focus-window-up; }
      Mod+J { focus-window-down; }

      Mod+Shift+H { move-column-left; }
      Mod+Shift+L { move-column-right; }
      Mod+Shift+K { move-window-up; }
      Mod+Shift+J { move-window-down; }

      // Spaces / Workspaces (physical Left Ctrl -> Alt via Kanata)
      Alt+1 { focus-workspace 1; }
      Alt+2 { focus-workspace 2; }
      Alt+3 { focus-workspace 3; }
      Alt+4 { focus-workspace 4; }
      Alt+5 { focus-workspace 5; }

      Alt+Shift+1 { move-column-to-workspace 1; }
      Alt+Shift+2 { move-column-to-workspace 2; }
      Alt+Shift+3 { move-column-to-workspace 3; }
      Alt+Shift+4 { move-column-to-workspace 4; }
      Alt+Shift+5 { move-column-to-workspace 5; }

      // Overview
      Alt+Up { toggle-overview; }

      // Column / gap / session controls
      Mod+N { switch-preset-column-width; }
      Mod+G { toggle-column-tabbed-display; }
      Mod+Equal { set-column-width "+10%"; }
      Mod+Minus { set-column-width "-10%"; }
      Mod+Shift+D { spawn "dms" "run"; }
      Mod+Ctrl+Q { spawn "dms" "ipc" "call" "lock" "lock"; }
      Mod+Shift+E { quit; }
    }
  '';
}