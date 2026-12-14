{
  config,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    inputs.plasma-manager.homeModules.plasma-manager
  ];

  programs.plasma = {
    enable = true;

    # Тема и раскладка (из прошлого шага)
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

    # Настройки самого Dolphin (например, показывать полный путь и скрытые файлы)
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
}
