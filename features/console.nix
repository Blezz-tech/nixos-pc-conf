# features/console.nix
{ ... }:
{
  flake.modules.nixos.console =
    { pkgs, ... }:
    {
      console = {
        earlySetup = true;
        font = "ter-v32n";
        packages = with pkgs; [ terminus_font ];

        # Переключение раскладки в TTY по Alt+Shift (по умолчанию включена латиница)
        keyMap = "ruwin_alt_sh-UTF-8";
      };

      # Отключаем системный писк спикера (pcspkr) при ошибках в консоли
      boot.blacklistedKernelModules = [ "pcspkr" ];
    };
}
