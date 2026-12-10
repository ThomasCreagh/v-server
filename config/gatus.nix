{ config, lib, pkgs, ... }:

let
  # email after 3 failed checks in a row, and again once it has recovered
  alerts = [{
    type = "email";
    failure-threshold = 3;
    success-threshold = 2;
    send-on-resolved = true;
  }];

  # status code check plus a warning well before an ACME renewal would be overdue
  site = group: name: url: status: {
    inherit name group url alerts;
    interval = "2m";
    conditions = [ "[STATUS] == ${toString status}" "[CERTIFICATE_EXPIRATION] > 240h" ];
  };

  tcp = group: name: address: {
    inherit name group alerts;
    url = "tcp://${address}";
    interval = "2m";
    conditions = [ "[CONNECTED] == true" ];
  };
in {
  # Runs here rather than on h-server so it can still send mail when h-server is down
  services.gatus = {
    enable = true;
    environmentFile = config.age.secrets.monitor-smtp.path;
    settings = {
      web = {
        address = "127.0.0.1";
        port = 8085;
      };
      alerting.email = {
        from = "monitor@0x74.net";
        username = "monitor@0x74.net";
        password = "\${SMTP_PASSWORD}";
        host = "mail.0x74.net";
        port = 465;
        to = "alerts@0x74.net";
      };
      endpoints = [
        (site "web" "thomascreagh.com" "https://thomascreagh.com/" 200)
        (site "web" "0x74.net" "https://0x74.net/" 200)
        (site "web" "gear" "https://gear.thomascreagh.com/" 200)
        (site "web" "weather" "https://weather.thomascreagh.com/" 200)
        (site "h-server" "vaultwarden" "https://vault.0x74.net/alive" 200)
        (site "h-server" "immich" "https://img.0x74.net/api/server/ping" 200)
        (site "h-server" "jellyfin" "https://jellyfin.0x74.net/health" 200)
        (site "h-server" "radicale" "https://rad.0x74.net/.web/" 200)
        (site "h-server" "webdav" "https://dav.0x74.net/" 401)
        (site "h-server" "opencloud" "https://files.0x74.net/status.php" 200)
        (site "h-server" "beszel" "https://monitor.0x74.net/" 200)
        (tcp "h-server" "tunnel (ssh)" "192.168.26.7:22")
        (tcp "h-server" "minecraft" "192.168.26.7:25565")
        (tcp "mail" "smtp" "mail.0x74.net:25")
        (tcp "mail" "submissions" "mail.0x74.net:465")
        (tcp "mail" "imaps" "mail.0x74.net:993")
      ];
    };
  };

  age.secrets.monitor-smtp = {
    file = ../secrets/monitor-smtp.age;
    mode = "0400";
  };
}
