# features/fonts.nix
{ ... }:
{
  # 1. Базовый набор шрифтов (подключается и на laptop, и на desktop)
  flake.modules.nixos.fonts =
    { pkgs, ... }:
    {
      fonts.packages = with pkgs; [
        cdrkit
        font-awesome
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

  # 2. Расширенный набор + все Nerd Fonts (подключается только на desktop поверх fonts)
  flake.modules.nixos.fonts-extra =
    { pkgs, lib, ... }:
    {
      fonts.packages =
        (with pkgs; [
          noto-fonts-lgc-plus
          ibm-plex
          source-han-sans
          source-code-pro
          source-sans
          source-sans-pro
          scientifica
          sarasa-gothic
          roboto
          wqy_microhei
          stix-two
          lmodern
          monocraft
          miracode
          dejavu_fonts
          eb-garamond
        ])
        ++ (builtins.filter lib.isDerivation (builtins.attrValues pkgs.nerd-fonts));
    };
}
