{ config, lib, pkgs, ... }:

{
  security.acme = {
    acceptTerms = true;
    defaults.email = "admin@0x74.net";
  };

  age.secrets.wireguard = {
    file = ../secrets/wireguard.age;
    owner = "systemd-network";
    mode = "0400";
  };

  networking.firewall = {
    allowedTCPPorts = [
      80    # http
      443   # https
      25    # email
      465   # email
      587   # email
      993   # email
      25565 # minecraft
    ];
    allowedUDPPorts = [
      51820 # wireguard
    ];
    # systemd.resolve, only for h-server over the tunnel
    interfaces.wg0 = {
      allowedTCPPorts = [ 53 ];
      allowedUDPPorts = [ 53 ];
    };
  };

  networking.nat = {
    enable = true;
    externalInterface = "enp1s0";
    internalInterfaces = [ "wg0" ];
    internalIPs = [ "192.168.26.0/24" ];
    forwardPorts = [
      { sourcePort = 25565; destination = "192.168.26.7:25565"; proto = "tcp"; }
    ];
  };

  networking.useNetworkd = true;
  services.resolved.settings.Resolve.DNSStubListenerExtra = "192.168.26.1";

  systemd.network = {
    enable = true;
    networks."10-enp1s0" = {
      matchConfig.Name = "enp1s0";
      linkConfig.MTUBytes = "1400";
      networkConfig.DHCP = "yes";
      address = [
        "2a01:4f8:1c1a:5f50::1/64"
      ];
      gateway = [
        "fe80::1"
      ];
    };

    networks."50-wg0" = {
      matchConfig.Name = "wg0";
      networkConfig = {
        IPv4Forwarding = true;
        IPv6Forwarding = true;
      };
      address = [
        "fd31:bf08:57cb::1/64"
        "192.168.26.1/24"
      ];
    };

    netdevs."50-wg0" = {
      netdevConfig = { Kind = "wireguard"; Name = "wg0"; MTUBytes = "1320"; };  
      wireguardConfig = {
        ListenPort = 51820;
        PrivateKeyFile = config.age.secrets.wireguard.path;
      };

      wireguardPeers = [
        {
          PublicKey = "1xJa2L6AcL2XcRY65J3rWMwRRWUZJBoSGtxe4SHrpXQ=";
          AllowedIPs = [
            "fd31:bf08:57cb::7/128"
            "192.168.26.7/32"
          ];
        }
      ];
    };
  };
}
