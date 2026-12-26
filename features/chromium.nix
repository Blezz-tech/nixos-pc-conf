# features/chromium.nix
{ ... }:
{
  flake.modules.nixos.chromium = {
    programs.chromium = {
      enable = true;
      extraOpts = {
        "SpellcheckEnabled" = true;
        "SpellcheckLanguage" = [
          "en-US"
          "ru"
          "zh-CN"
        ];
      };
    };
  };
}
