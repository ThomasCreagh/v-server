{ config, lib, pkgs, ... }:

{
  # Reports to the Beszel hub on h-server (monitor.0x74.net), which connects in over the tunnel
  services.beszel.agent = {
    enable = true;
    # hub's public key, so only that hub can read this agent
    environment.KEY = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBg83hOR8dYn3BgY/07mfKmbPicuYhQF5M2VMbYKPLeg";
  };

  networking.firewall.interfaces.wg0.allowedTCPPorts = [ 45876 ];
}
