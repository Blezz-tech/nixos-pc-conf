# features/nh.nix
{ ... }:
{
  flake.modules.nixos.nh =
    { username, ... }:
    {
      # nix helper: nh os switch / nh clean all вместо ручного nixos-rebuild
      programs.nh = {
        enable = true;
        # Значение уходит в NH_FLAKE. Завершающий слэш нужен: nh склеивает путь
        # с именем флейка. Домашний каталог берём из username, а не из константы
        flake = "/home/${username}/nixos-pc-conf/";
      };
    };
}
