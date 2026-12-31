# Программы, у которых есть готовый модуль home-manager: включаются одной опцией,
# пакет в home.packages добавлять не нужно. Приложения без модуля — в common.nix
# или в тематических packs/.
{ config, pkgs, ... }: {
  programs = {
    bun.enable = true;
    java.enable = true;
    fastfetch.enable = true;
    # freetube.enable = true;
    pandoc.enable = true;
    yt-dlp.enable = true;

    # Менеджер паролей: autostart кладёт его в трей при входе в сессию
    keepassxc = {
      enable = true;
      autostart = true;
      settings = {
        General = {
          ConfigVersion = 2;
        };
        Browser = {
          Enabled = true;
          UpdateBinaryPath = false;
        };
        GUI = {
          ApplicationTheme = "dark";
          TrayIconAppearance = "monochrome-light";
          ShowTrayIcon = true;
          MinimizeToTray = true;
          MinimizeOnClose = true;
          MinimizeOnStartup = true;
        };
        PasswordGenerator = {
          AdvancedMode = true;
          Length = 20;
          Logograms = true;
          Punctuation = true;
          WordCount = 9;
          WordList = "${config.xdg.configHome}/keepassxc/wordlists/diceware.ru.txt";
          WordSeparator = " ";
        };
      };
    };
  };

  xdg.configFile."keepassxc/wordlists/diceware.ru.txt".source =
    "${pkgs.blezz-pkgs.diceware-ru}/share/keepassxc/wordlists/diceware.ru.txt";
}
