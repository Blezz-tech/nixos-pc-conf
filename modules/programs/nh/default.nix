{
  config,
  lib,
  username,
  ...
}:
let
  cfg = config.mySystem.programs.nh;
in
{
  options.mySystem.programs.nh = {
    enable = lib.mkEnableOption "Nix Helper (nh) utility";
  };

  config = lib.mkIf cfg.enable {
    programs.nh = {
      enable = true;
      flake = "/home/${username}/media/documents/nixos";
    };
  };
}
