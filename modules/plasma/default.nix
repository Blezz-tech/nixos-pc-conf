{
  config,
  lib,
  pkgs,
  username,
  ...
}:

let
  cfg = config.mySystem.desktop.plasma;
in
{
  # Создаем переключатель mySystem.desktop.plasma.enable
  options.mySystem.desktop.plasma = {
    enable = lib.mkEnableOption "KDE Plasma 6 desktop environment";
  };

  # Всё, что внутри, применится только при enable = true
  config = lib.mkIf cfg.enable {
    services = {
      desktopManager.plasma6.enable = true;

      displayManager = {
        plasma-login-manager.enable = true;
        autoLogin = {
          enable = false;
          user = username;
        };
      };
    };

    # Отключаем лишние компоненты KDE (почту/органайзер)
    programs.kde-pim.enable = false;

    # Интеграция браузеров с Plasma
    programs.chromium.enablePlasmaBrowserIntegration = true;

    # Системные утилиты и диагностика графики/Wayland для KDE
    environment.systemPackages = with pkgs; [
      kdePackages.kdialog
      aha
      clinfo
      # eglinfo
      # glxinfo # mesa-demos
      vulkan-tools
      wayland-utils
    ];

    programs.partition-manager.enable = true;

    # Автоматически подключаем пользовательские настройки Plasma в Home Manager
    home-manager.users.${username} = {
      imports = [
        ./plasma.nix
      ];
    };
  };
}
