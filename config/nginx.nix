{ config, lib, pkgs, ... }:
{
  services.nginx = {
    enable = true;
    recommendedProxySettings = true;
    recommendedTlsSettings = true;
  
    virtualHosts = {
      "mail.0x74.net" = {
        forceSSL = true;
        enableACME = true;
        locations."/" = {
          proxyPass = "http://127.0.0.1:8080";
          proxyWebsockets = true;
        };
      };
      "jellyfin.0x74.net" = {
        forceSSL = true;
        enableACME = true;
        locations."/" = {
          proxyPass = "http://192.168.26.7:8096";
          proxyWebsockets = true;
        };
      };
      "0x74.net" = {
        forceSSL = true;
        enableACME = true;
        serverAliases = [ "www.0x74.net" ];
        locations."/" = {
          root = "/var/www/0x74.net";
        };
        locations."~ /\\.git".return = "404";
        extraConfig = ''
          add_header Strict-Transport-Security "max-age=31536000; includeSubDomains; preload" always;
          add_header X-Frame-Options "DENY" always;
          add_header X-Content-Type-Options "nosniff" always;
          add_header Referrer-Policy "strict-origin-when-cross-origin" always;
          add_header Content-Security-Policy "default-src 'self'; script-src 'self'; style-src 'self'; img-src 'self'; frame-ancestors 'none'; form-action 'self'; base-uri 'self';" always;
        '';
      };
      "thomascreagh.com" = {
        forceSSL = true;
        enableACME = true;
        serverAliases = [ "www.thomascreagh.com" ];
        locations."/" = {
          root = "/var/www/thomascreagh.com";
        };
        locations."~ /\\.git".return = "404";
        extraConfig = ''
          #add_header Strict-Transport-Security "max-age=31536000; includeSubDomains; preload" always;
          add_header X-Frame-Options "DENY" always;
          add_header X-Content-Type-Options "nosniff" always;
          add_header Referrer-Policy "strict-origin-when-cross-origin" always;
          add_header Content-Security-Policy "default-src 'self'; script-src 'self'; style-src 'self'; img-src 'self'; frame-ancestors 'none'; form-action 'self'; base-uri 'self';" always;
        '';
      };
      "gear.thomascreagh.com" = {
        forceSSL = true;
        enableACME = true;
        # acmeRoot = "/var/lib/acme/acme-challenge";
        locations."/" = {
          proxyPass = "http://192.168.26.7:8001";
          proxyWebsockets = true;
        };
        locations."/uploads/" = {
          proxyPass = "http://192.168.26.7:8001";
          extraConfig = ''
            proxy_buffering off;
          '';
        };
      };
      "weather.thomascreagh.com" = {
        forceSSL = true;
        enableACME = true;
        locations."/" = {
          proxyPass = "http://192.168.26.7:3001";
          proxyWebsockets = true;
        };
      };
      "monitor.0x74.net" = {
        forceSSL = true;
        enableACME = true;
        locations."/" = {
          proxyPass = "http://192.168.26.7:8091";
          proxyWebsockets = true;
        };
      };
      "vault.0x74.net" = {
        forceSSL = true;
        enableACME = true;
        locations."/" = {
          proxyPass = "http://192.168.26.7:8222";
          proxyWebsockets = true;
        };
      };
      "img.0x74.net" = {
        forceSSL = true;
        enableACME = true;
        locations."/" = {
          proxyPass = "http://192.168.26.7:2283";
          proxyWebsockets = true;
          recommendedProxySettings = true;
          extraConfig = ''
            client_max_body_size 50000M;
            proxy_read_timeout   600s;
            proxy_send_timeout   600s;
            send_timeout         600s;
          '';
        };
      };
      "rad.0x74.net" = {
        forceSSL = true;
        enableACME = true;
        locations."/" = {
          proxyPass = "http://192.168.26.7:5232";
          proxyWebsockets = true;
        };
      };
      "files.0x74.net" = {
        forceSSL = true;
        enableACME = true;
        locations."/" = {
          proxyPass = "http://192.168.26.7:9200";
          proxyWebsockets = true;
          extraConfig = ''
            client_max_body_size 0;
            proxy_request_buffering off;
            proxy_buffering off;
            proxy_read_timeout   600s;
            proxy_send_timeout   600s;
          '';
        };
      };
      "dav.0x74.net" = {
        forceSSL = true;
        enableACME = true;
        locations."/" = {
          proxyPass = "http://192.168.26.7:8090";
          extraConfig = ''
            client_max_body_size 0;
            proxy_request_buffering off;
            proxy_buffering off;
            proxy_read_timeout   600s;
            proxy_send_timeout   600s;
          '';
        };
      };
    };
  };
}
