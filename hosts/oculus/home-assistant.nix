{
  config,
  domain,
  ...
}: let
  dbUser = "hass";
  dbName = "hass";
in {
  services = {
    home-assistant = {
      enable = true;
      extraComponents = ["matter"];
      extraPackages = python3Packages: [python3Packages.psycopg2];
      config = {
        default_config = {};
        homeassistant = {
          name = "Home";
          unit_system = "metric";
          time_zone = "Europe/Berlin";
        };
        recorder.db_url = "postgresql://${dbUser}@/${dbName}?host=/run/postgresql";
        "automation ui" = "!include automations.yaml";
        "scene ui" = "!include scenes.yaml";
        "script ui" = "!include scripts.yaml";
      };
    };

    matterjs-server = {
      enable = true;
      extraArgs = ["--vendorid=4939"];
    };

    postgresql = {
      ensureDatabases = [dbName];
      ensureUsers = [
        {
          name = dbUser;
          ensureDBOwnership = true;
        }
      ];
    };

    nginx.virtualHosts."home.${domain}" = {
      forceSSL = true;
      useACMEHost = domain;
      locations."/" = {
        proxyPass = "http://127.0.0.1:8123";
        proxyWebsockets = true;
      };
    };
  };

  systemd.services.home-assistant = {
    after = ["postgresql.service" "matterjs-server.service"];
    requires = ["postgresql.service"];
    wants = ["matterjs-server.service"];
  };

  backup = {
    paths = [
      "${config.services.home-assistant.configDir}/.storage"
      "${config.services.home-assistant.configDir}/automations.yaml"
      "${config.services.home-assistant.configDir}/scenes.yaml"
      "${config.services.home-assistant.configDir}/scripts.yaml"
      "/var/lib/private/matterjs-server"
    ];
    exclude = [
      "/var/lib/private/matterjs-server/ota"
      "/var/lib/private/matterjs-server/**/matter.lock"
      "/var/lib/private/matterjs-server/**/matter.pid"
    ];
    databases = [dbName];
  };
}
