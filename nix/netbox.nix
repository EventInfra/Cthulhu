{
  config,
  lib,
  pkgs,
  ...
}:
let
  mCfg = config.services.cthulhu.mqtt;
  cfg = config.services.cthulhu.netbox;
in
{
  config = lib.mkIf cfg.enable {
    environment.etc."cthulhu/netbox.toml" = {
      source = pkgs.writers.writeTOML "netbox.toml" {
        Heaven = {
          host = mCfg.host;
          port = mCfg.port;
          id = cfg.mqttId;
        };
        NetBox = {
          url = cfg.url;
          token = cfg.token;
          target_status = cfg.targetStatus;
        };
      };
    };

    systemd.services."cthulhu-netbox" = {
      enable = true;
      after = [ "network.target" ];
      requires = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];
      description = "Cthulhu - netbox";
      serviceConfig = {
        Type = "simple";
        ExecStart = "${cfg.package}/bin/cthulhu-netbox -c /etc/cthulhu/netbox.toml";
        Environment = "RUST_BACKTRACE=1";
        Restart = "on-failure";
        RestartSec = "5s";
        ConditionPathExists = "/etc/cthulhu/netbox.toml";
      };
    };
  };
}
