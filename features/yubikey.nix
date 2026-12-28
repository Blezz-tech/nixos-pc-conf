{ ... }:
{
  flake.modules.nixos.yubikey =
    { pkgs, ... }:
    {
      # Демон смарт-карт (для OpenPGP, PIV, Yubico Authenticator, age-plugin-yubikey)
      services.pcscd.enable = true;

      # Udev-правила для доступа без прав root
      services.udev.packages = [ pkgs.yubikey-personalization ];

      # Утилиты для работы с ключом
      environment.systemPackages = with pkgs; [
        yubikey-manager    # ykman
        yubioath-flutter   # Yubico Authenticator (TOTP)
        age-plugin-yubikey # для age / sops-nix
        pam_u2f            # генерация ключей для PAM (pamu2fcfg)
        blezz-pkgs.yk-check-hmac
      ];

      # PAM U2F (раскомментируйте после создания ~/.config/Yubico/u2f_keys)
      # security.pam.u2f = {
      #   enable = true;
      #   settings.cue = true;
      # };
      # security.pam.services = {
      #   login.u2fAuth = true;
      #   sudo.u2fAuth = true;
      # };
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
