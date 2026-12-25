{ config, pkgs, ... }:

{
  fileSystems."/mnt/ext" = {
    device = "/dev/disk/by-uuid/7528885a-e4a8-4f29-a515-ceed08c00a87";
    fsType = "ext4";
    options = [
      "defaults"
      "nofail"
      "x-systemd.automount"
      "x-systemd.idle-timeout=10min"
    ];
  };

  virtualisation.oci-containers.backend = "docker";

  # Open the default ports in the firewall
  networking.firewall.allowedTCPPorts = [ 3923 4533 8081 ];

  virtualisation.oci-containers.containers = {
    copyparty = {
      image = "docker.io/copyparty/ac:latest";
      ports = [ "3923:3923" ];
      volumes = [
        "/home/yasiru/docker/copyparty:/cfg"
        "/home/yasiru/Documents:/w/Documents:rw"
        "/home/yasiru/Downloads:/w/Downloads:rw"
        "/home/yasiru/Music:/w/Music:rw"
        "/home/yasiru/Pictures:/w/Pictures:rw"
        "/home/yasiru/Videos:/w/Videos:rw"
        "/home/yasiru/.dotfiles:/w/dotfiles:rw"
        "/mnt/ext:/w/hdd:rw"
      ];
      cmd = [ "-v" "/w::rwmd" ];
    };

    navidrome = {
      image = "deluan/navidrome:latest";
      ports = [ "4533:4533" ];
      volumes = [
        "/home/yasiru/docker/navidrome/data:/data"
        "/home/yasiru/Music/navidrome:/navidrome"
        "/home/yasiru/Music/yasindu:/yasindu"
      ];
      environment = {
        ND_LASTFM_ENABLED = "true";
        ND_LASTFM_APIKEY = "956a19b94112e184f4dca4a0dd015980";
        ND_LASTFM_SECRET = "6bfc4969f1942cb838e45c68feef40ca";
        ND_SCANINTERVAL = "1h";
        ND_MUSICFOLDER = "/music";
        ND_ENABLEMEDIAFILECOVERART = "false";
        ND_PLUGINS_ENABLED = "true";
        ND_PLUGINS_FOLDER = "/data/plugins";
        ND_LYRICSPRIORITY = ".ttml,.elrc,.lrc,.srt,.txt,embedded,nd-lyrics";
      };
    };

    metube = {
      image = "ghcr.io/alexta69/metube";
      ports = [ "8081:8081" ];
      volumes = [
        "/home/yasiru/docker/metube:/downloads/.metube"
        "/home/yasiru/Downloads/metube:/downloads"
      ];
      environment = {
        DEFAULT_OPTION_AUTO_START = "false";
        DOWNLOAD_MODE = "active";
      };
    };
  };
}