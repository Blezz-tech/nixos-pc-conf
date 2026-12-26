{
  username,
  ...
}:
{
  # Без dconf часть приложений (KDE-виджеты, gnome-части) ругается на отсутствие
  # хранилища настроек
  programs.dconf.enable = true;

  # Разгон и управление вентиляторами для AMD GPU
  programs.corectrl.enable = true;

  # appimage-run: binfmt регистрирует обработчик, чтобы AppImage запускался
  # двойным щелчком без предварительного appimage-run
  programs.appimage = {
    enable = true;
    binfmt = true;
  };
}
