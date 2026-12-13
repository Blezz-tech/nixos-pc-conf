{ config, lib, ... }:
let
  cfg = config.mySystem.core;
in
{
  config = lib.mkIf cfg.enable {
    # Configure network connections interactively with nmcli or nmtui.
    networking.networkmanager.enable = true;

    services.openssh = {
      enable = true;
      ports = [ 22 ];
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
      };
    };
  };
}
