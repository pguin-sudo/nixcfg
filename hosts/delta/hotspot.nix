{ ... }:
{
  networking.networkmanager.ensureProfiles = {
    environmentFiles = [ "/etc/hotspot-secrets.env" ];
    profiles.hotspot = {
      connection = {
        id = "hotspot";
        type = "wifi";
        interface-name = "wlp2s0f0u5";
        autoconnect = true;
      };
      wifi = {
        mode = "ap";
        ssid = "$HOTSPOT_SSID";
      };
      wifi-security = {
        key-mgmt = "wpa-psk";
        psk = "$HOTSPOT_PSK";
      };
      ipv4.method = "shared";
      ipv6.method = "ignore";
    };
  };

  networking.nftables.tables.mss-clamp = {
    family = "inet";
    content = ''
      chain forward {
        type filter hook forward priority mangle; policy accept;
        iifname "wlp2s0f0u5" tcp flags syn tcp option maxseg size set rt mtu
      }
    '';
  };
}
