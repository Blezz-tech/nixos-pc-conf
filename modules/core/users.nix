{
  config,
  lib,
  username,
  pkgs,
  ...
}:
let
  cfg = config.mySystem.core;
in
{
  config = lib.mkIf cfg.enable {
    users = {
      defaultUserShell = pkgs.zsh;

      users.${username} = {
        isNormalUser = true;
        initialPassword = "12345";
        extraGroups = [
          "networkmanager"
          "wheel"
          "wireshark"
          "scanner"
          "lp"
        ];
        packages = with pkgs; [
          tree
        ];
      };
    };

    programs.zsh.enable = true;
  };
}
