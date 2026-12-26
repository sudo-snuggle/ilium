{ pkgs, ... }:

let
  interface = "wlp9s0";
  address = "192.168.1.9";
  gateway = "192.168.1.1"; # check with: ip route
in
{
  networking.networkmanager.enable = true;

  # Sets a static IP on whatever Wi-Fi connection is already saved and active
  systemd.services.static-ip = {
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    path = [ pkgs.networkmanager ];
    serviceConfig.Type = "oneshot";
    script = ''
      con=$(nmcli -g GENERAL.CONNECTION device show ${interface})
      if [ -z "$con" ]; then
        echo "${interface} is not connected" >&2
        exit 1
      fi
      nmcli connection modify "$con" \
        ipv4.method manual \
        ipv4.addresses ${address}/24 \
        ipv4.gateway ${gateway} \
        ipv4.dns ${gateway}
      nmcli device reapply ${interface}
    '';
  };
}