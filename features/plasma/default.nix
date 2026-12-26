{ inputs, ... }:
{
  # 1. Системная часть (подключается через nixosFeatures.plasma)
  flake.modules.nixos.plasma =
    {
      lib,
      pkgs,
      username,
      ...
    }:
    {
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

      # Отключаем KDE PIM (~178 МиБ)
      programs.kde-pim.enable = false;

      # Интеграция браузеров с Plasma
      programs.chromium.enablePlasmaBrowserIntegration = true;

      # Wayland-режим для Electron-приложений (VS Code, Discord, Obsidian)
      environment.sessionVariables.NIXOS_OZONE_WL = "1";

      # Системные утилиты и диагностика графики/Wayland для KDE
      environment.systemPackages = with pkgs; [
        wl-clipboard # Общий буфер обмена Wayland (нужен для nvim, терминала и т.д.)
        kdePackages.kdialog
        aha
        clinfo
        # eglinfo
        # glxinfo # mesa-demos
        vulkan-tools
        wayland-utils
      ];

      programs.partition-manager.enable = true;
    };

  # 2. Пользовательская часть (подключается через hmFeatures.plasma-manager)
  flake.modules.homeManager.plasma-manager = {
    imports = [
      inputs.plasma-manager.homeModules.plasma-manager
    ];

    programs.plasma = {
      enable = true;

      workspace = {
        lookAndFeel = "org.kde.breezedark.desktop";
        colorScheme = "BreezeDark";
        iconTheme = "breeze-dark";
      };

      input.keyboard = {
        layouts = [
          { layout = "us"; }
          { layout = "ru"; }
        ];
        options = [
          "grp:alt_shift_toggle"
        ];
      };

      configFile."dolphinrc" = {
        "General" = {
          "EditableUrl" = true;
          "ShowFullPath" = true;
        };
      };
    };

    # Добавляем «Корень» (/) в «Точки входа» (левую панель Dolphin)
    xdg.dataFile."user-places.xbel" = {
      source = ./user-places.xml;
    };
  };
}
