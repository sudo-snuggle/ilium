{ config, pkgs, ... }:

let
  iconsDir = "${config.home.homeDirectory}/Downloads/icons";
  tvAppsDir = "${config.home.homeDirectory}/.local/share/tv-apps";

  # Add apps here — nothing below this list mentions any specific app name.
  # Convention: ~/Downloads/icons/<lowercase-name>.png and <lowercase-name>-bg.jpg
  # (Use optional `icon = "...";` or `bg = "...";` only if a file doesn't follow the convention.)
  apps = [
    { name = "YouTube";   cmd = "VacuumTube --fullscreen"; }
    { name = "Terminal";  cmd = "kitty"; }
    { name = "Feishin";   cmd = "feishin"; }
    { name = "Steam";     cmd = "steam -tenfoot"; }
    { name = "Google TV"; cmd = "waydroid"; }

    
  ];

  slugOf = app: pkgs.lib.toLower (builtins.replaceStrings [ " " ] [ "-" ] app.name);
  isMultiline = s: builtins.match ".*\n.*" s != null;

  launcherFor = app:
    let slug = slugOf app;
    in {
      name = "${tvAppsDir}/${slug}.sh";
      value = {
        executable = true;
        text =
          if isMultiline app.cmd then ''
            #!/usr/bin/env bash
            set -euo pipefail
            ${app.cmd}
          '' else ''
            #!/usr/bin/env bash
            exec ${app.cmd}
          '';
      };
    };

  mkEntry = app:
    let
      slug = slugOf app;
      icon = app.icon or "${slug}.png";
      bg   = app.bg   or "${slug}-bg.jpg";
    in ''
      game: ${app.name}
      file: ${slug}.sh
      launch: ${tvAppsDir}/${slug}.sh
      assets.boxFront: ${iconsDir}/${icon}
      assets.tile: ${iconsDir}/${icon}
      assets.logo: ${iconsDir}/${icon}
      assets.background: ${iconsDir}/${bg}
    '';
in
{
  home.packages = with pkgs; [
    pegasus-frontend
    gamemode
  ];

  home.file = {
    ".config/pegasus-frontend/settings.txt".text = ''
      general.theme: themes/Clean-Covers
      general.fullscreen: true
    '';

    ".config/pegasus-frontend/game_dirs.txt".text = "${tvAppsDir}\n";

    "${tvAppsDir}/metadata.pegasus.txt".text = ''
      collection: Apps
      launch: {file.path}

      ${builtins.concatStringsSep "\n" (map mkEntry apps)}
    '';
  }
  // builtins.listToAttrs (map launcherFor apps);
}