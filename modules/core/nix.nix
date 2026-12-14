{
  config,
  lib,
  username,
  ...
}:
let
  cfg = config.mySystem.core;
in
{
  config = lib.mkIf cfg.enable {
    nixpkgs.config.allowUnfree = true;

    nix = {
      optimise.automatic = true;

      settings = {
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        auto-optimise-store = true;
        # substituters = [
        #   "https://cache.nixos.org/"
        # ];
        # trusted-substituters = [
        #   "https://digitallyinduced.cachix.org"
        # ];
        # trusted-public-keys = [
        #   "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        #   "digitallyinduced.cachix.org-1:y+wQvrnxQ+PdEsCt91rmvv39qRCYzEgGQaldK26hCKE="
        # ];
        # max-jobs = 1;
      };
      settings = {
      };

      gc = {
        automatic = true;
        dates = "daily";
        options = "--delete-older-than 14d";
      };
    };
  };
}
