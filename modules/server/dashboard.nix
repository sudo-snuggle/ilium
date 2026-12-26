{ ... }:

let
  # The address you type in your browser to reach the server (LAN IP or hostname)
  host = "192.168.1.9";
  port = 8082;

  app = name: appPort: icon: description:
    let url = "http://${host}:${toString appPort}";
    in {
      ${name} = {
        inherit icon description;
        href = url;
        siteMonitor = url; # shows whether it's up
      };
    };
in
{
  services.homepage-dashboard = {
    enable = true;
    listenPort = port;
    openFirewall = true;
    allowedHosts = "localhost:${toString port},127.0.0.1:${toString port},${host}:${toString port},192.168.1.8:${toString port}";
    settings = {
      title = "Home Server";
      theme = "dark";
      color = "slate";
    };

    widgets = [
      { resources = { cpu = true; memory = true; disk = [ "/" "/mnt/ext" ]; }; }
      { datetime = { format = { timeStyle = "short"; dateStyle = "medium"; }; }; }
    ];

    # name, port, icon, description
    services = [
      {
        "Media" = [
          (app "Jellyfin" 8096 "jellyfin.png" "Videos")
          (app "Navidrome" 4533 "navidrome.png" "Music")
          (app "PinchTube" 8150 "mdi-youtube" "Watch saved YouTube videos")
        ];
      }
      {
        "Downloads" = [
          (app "MeTube" 8081 "metube.png" "One-off video downloads")
          (app "Pinchflat" 8945 "pinchflat.png" "Channel downloads")
          (app "Telegram" 3000 "telegram.png" "Telegram media")
        ];
      }
      {
        "Files" = [
          (app "Copyparty" 3923 "mdi-folder-network" "File sharing")
        ];
      }
    ];
  };
}