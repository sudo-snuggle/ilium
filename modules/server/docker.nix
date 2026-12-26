{ config, pkgs, ... }:

{
  fileSystems."/mnt/ext" = {
    device = "/dev/disk/by-uuid/7528885a-e4a8-4f29-a515-ceed08c00a87";
    fsType = "ext4";
    options = [
      "defaults"
      "nofail"
      "x-systemd.automount"
      # No idle-timeout: containers keep this disk in use permanently
    ];
  };

  virtualisation.oci-containers.backend = "docker";

  networking.firewall.allowedTCPPorts = [ 3000 3923 4533 8081 8096 8150 8945 ];

  # Create these up front so Docker doesn't create them as root
  systemd.tmpfiles.rules = [
    "d /home/yasiru/Videos/youtube 0755 yasiru users -"
    "d /home/yasiru/docker/pinchflat 0755 yasiru users -"
    "d /home/yasiru/docker/pinchtube/config 0755 yasiru users -"
    "d /home/yasiru/docker/pinchtube/cache 0755 yasiru users -"
    "d /home/yasiru/docker/telegram 0755 yasiru users -"
    "d /home/yasiru/docker/jellyfin 0755 yasiru users -"
    "d /home/yasiru/docker/jellyfin/config 0755 yasiru users -"
    "d /home/yasiru/docker/jellyfin/cache 0755 yasiru users -"
    "d /var/lib/secrets 0700 root root -"
"f /var/lib/secrets/navidrome.env 0600 root root -"
  ];

  # Only start these once the HDD is mounted, and make sure the folder exists
  systemd.services.docker-telegram-downloader = {
    unitConfig.RequiresMountsFor = "/mnt/ext";
    preStart = "install -d -o 1000 -g 100 /mnt/ext/telegram";
  };
  systemd.services.docker-jellyfin = {
    unitConfig.RequiresMountsFor = "/mnt/ext";
    preStart = "install -d -o 1000 -g 100 /mnt/ext/telegram";
  };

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
      environmentFiles = [ "/var/lib/secrets/navidrome.env" ];
      environment = {
        ND_LASTFM_ENABLED = "true";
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

    pinchflat = {
      image = "ghcr.io/kieraneglin/pinchflat:latest";
      ports = [ "8945:8945" ];
      volumes = [
        "/home/yasiru/docker/pinchflat:/config"
        "/home/yasiru/Videos/youtube:/downloads"
      ];
      environment.TZ = "Asia/Colombo";
    };

    pinchtube = {
      image = "ghcr.io/cosmicthing2/pinchtube:latest";
      ports = [ "8150:8080" ];
      volumes = [
        "/home/yasiru/Videos/youtube:/media:ro"
        "/home/yasiru/docker/pinchtube/config:/config"
        "/home/yasiru/docker/pinchtube/cache:/cache"
      ];
      environment = {
        PUID = "1000";
        PGID = "100";
        TZ = "Asia/Colombo";
      };
    };

    telegram-downloader = {
      image = "ghcr.io/botnick/telegram-media-downloader:latest";
      ports = [ "3000:3000" ];
      volumes = [
        "/home/yasiru/docker/telegram:/app/data"
        "/mnt/ext/telegram:/app/data/downloads"
      ];
      environment.TZ = "Asia/Colombo";
    };

    jellyfin = {
      image = "docker.io/jellyfin/jellyfin:latest";
      ports = [ "8096:8096" ];
      user = "1000:100";
      volumes = [
        "/home/yasiru/docker/jellyfin/config:/config"
        "/home/yasiru/docker/jellyfin/cache:/cache"
        "/mnt/ext/telegram:/media/telegram:ro"
      ];
      environment.TZ = "Asia/Colombo";
    };
  };
}