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

  # nix helper: nh os switch / nh clean all вместо ручного nixos-rebuild
  programs.nh = {
    enable = true;
    # Значение уходит в NH_FLAKE. Завершающий слэш нужен: nh склеивает путь
    # с именем флейка. Домашний каталог берём из username, а не из константы
    flake = "/home/${username}/nixos-pc-conf/";
  };


  # appimage-run: binfmt регистрирует обработчик, чтобы AppImage запускался
  # двойным щелчком без предварительного appimage-run
  programs.appimage = {
    enable = true;
    binfmt = true;
  };
}
