# features/desktop-utils.nix
{ ... }:
{
  flake.modules.nixos.desktop-utils = {
    # Без dconf часть приложений (KDE-виджеты, gnome-части) ругается на отсутствие
    # хранилища настроек
    programs.dconf.enable = true;

    # appimage-run: binfmt регистрирует обработчик, чтобы AppImage запускался
    # двойным щелчком без предварительного appimage-run
    programs.appimage = {
      enable = true;
      binfmt = true;
    };
  };
}
