# features/locale.nix
{ ... }:
{
  # Общее для всех машин (включая сервер)
  flake.modules.nixos.locale = {
    time.timeZone = "Europe/Moscow";
    i18n.supportedLocales = [
      "en_US.UTF-8/UTF-8"
      "ru_RU.UTF-8/UTF-8"
      "zh_CN.UTF-8/UTF-8"
    ];
  };

  # Для десктопа и ноутбука (все LC_* автоматически станут ru_RU.UTF-8)
  flake.modules.nixos.locale-ru = {
    i18n.defaultLocale = "ru_RU.UTF-8";
  };

  # Для сервера (английские логи и консоль, но с поддержкой кириллицы)
  flake.modules.nixos.locale-en = {
    i18n.defaultLocale = "en_US.UTF-8";
  };
}
