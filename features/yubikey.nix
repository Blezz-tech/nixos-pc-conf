{ ... }:
{
  flake.modules.nixos.yubikey =
    { config, pkgs, ... }:
    {
      # Демон смарт-карт (для OpenPGP, PIV, Yubico Authenticator, age-plugin-yubikey)
      services.pcscd.enable = true;

      # Udev-правила для доступа без прав root
      services.udev.packages = [ pkgs.yubikey-personalization ];

      # Утилиты для работы с ключом
      environment.systemPackages = with pkgs; [
        yubikey-manager    # ykman
        yubioath-flutter   # Yubico Authenticator (TOTP)
        age-plugin-yubikey # плагин age для YubiKey
        pam_u2f            # генерация ключей для PAM (pamu2fcfg)
        blezz-pkgs.yk-check-hmac
      ];

      # Подключаем плагин YubiKey для sops-nix
      sops.age.plugins = [ pkgs.age-plugin-yubikey ];

      # Расшифровка u2f_keys из sops-nix (права 0444 обязательны для работы sudo)
      sops.secrets."yubikey/u2f_keys" = {
        mode = "0444";
      };

      # Настройка PAM U2F для sudo
      security.pam.u2f = {
        enable = true;
        control = "required"; # Требовать и пароль, и касание YubiKey
        settings = {
          cue = true; # Выводить подсказку "Please touch the device."
          authfile = config.sops.secrets."yubikey/u2f_keys".path;
        };
      };

      security.pam.services = {
        sudo.u2fAuth = true;
      };
    };

  flake.modules.homeManager.yubikey = {
    # Отдаём управление ридером в pcscd, чтобы scdaemon не блокировал карту
    programs.gpg = {
      enable = true;
      scdaemonSettings = {
        disable-ccid = true;
      };
    };
  };
}
