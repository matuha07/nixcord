{ config, ... }:
{
  services.beszel.hub = {
      enable = true;
      environment = {
        APP_URL = "http://localhost:8090";
      };
    };

    services.beszel.agent = {
        enable = true;
        smartmon.enable = true;

        environment = {
             HUB_URL = "http://127.0.0.1:8090";
             LISTEN = "45876";
             SMART_INTERVAL = "1h";
        };
        environmentFile = config.age.secrets.beszel.path;
    };
}
