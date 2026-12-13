{
  config,
  lib,
  username,
  pkgs,
  ...
}:
let
  cfg = config.mySystem.fonts;
in
{
  options.mySystem.fonts = {
    enable = lib.mkEnableOption "System fonts";
  };

  config = lib.mkIf cfg.enable {
    fonts.packages = with pkgs; [
      cdrkit

      # nerdfonts
      font-awesome
      # scientifica
      pkgs.ocr-a

      # Шрифты paratype
      paratype-pt-sans
      paratype-pt-mono
      paratype-pt-serif

      # Шрифты terminus
      terminus_font

      # Шрифты noto
      noto-fonts
      noto-fonts-cjk-serif
      noto-fonts-cjk-sans
      noto-fonts-color-emoji

      # Шрифты windows
      corefonts
      vista-fonts

      # Замена шрифтов Windows
      liberation_ttf

      # Mono
      hack-font
    ];
  };
}
