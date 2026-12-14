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
    plasma-manager.enable = lib.mkEnableOption "Plasma manager for KDE Plasma 6";
  };

  # Всё, что внутри, применится только при enable = true
  config = lib.mkIf cfg.enable {
    services = {
      desktopManager.plasma6.enable = true;

      displayManager = {
        plasma-login-manager.enable = true;
        autoLogin = {
          enable = lib.mkDefault false;
          user = lib.mkDefault username;
        };
      };
    };

    # plasma6 ставит programs.kde-pim.enable = mkDefault true (nixpkgs/nixos/modules/
    # services/desktop-managers/plasma6.nix), и тогда прилетает весь KDE PIM:
    # akonadi, kmail, kontact, korganizer, akregator (~178 МиБ). Явный false это
    # перекрывает. Без этой строки набор пакетов системы вырастет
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

    home-manager = lib.mkIf cfg.plasma-manager.enable {
      # Автоматически подключаем пользовательские настройки Plasma в Home Manager
      users.${username} = {
        imports = [
          ./plasma.nix
        ];
      };
    };
  };
}
