{ config, lib, ... }:
let
  cfg = config.mySystem.core;
in
{
  config = lib.mkIf cfg.enable {

    networking.firewall = {
      enable = true;
      # allowedTCPPorts = [ ];
      # allowedUDPPorts = [ ];
    };
  };
}
