# features/fonts.nix
{ ... }:
{
  flake.modules.nixos.fonts =
    { pkgs, ... }:
    {
      fonts.packages = with pkgs; [
        cdrkit

        # nerdfonts
        font-awesome
        # scientifica
        ocr-a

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
