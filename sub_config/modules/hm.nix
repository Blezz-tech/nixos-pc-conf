{
  config,
  lib,
  username,
  pkgs,
  ...
}:
let
  cfg = config.mySystem.home-manager;
in
{
  options.mySystem.home-manager = {
    enable = lib.mkEnableOption "Home manager";
  };

  config = lib.mkIf cfg.enable {
    home-manager.users.${username} = {
      imports = [
        ../home
      ];
    };
  };
}
