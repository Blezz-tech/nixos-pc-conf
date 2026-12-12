{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.mySystem.core;
in
{
  config = lib.mkIf cfg.enable {
    # List packages installed in system profile. To search, run:
    # $ nix search wget
    environment.systemPackages = with pkgs; [
      # alacritty

      nixfmt

      xdg-utils
      git
      wget
      curl
      chromium
      vscode
      # wireshark
      pwgen
      keepassxc
      parted
      # kdePackages.yakuake
      # code-cursor
      ntfs3g

      home-manager

      # Аудио видео проигрыватели
      vlc
    ];
  };
}
