{ inputs, ... }:
{
  flake.modules.nixos.zapret-discord-youtube =
    { lib, ... }:
    {
      imports = [
        # Подключаем модуль с утилитой тестирования (sudo zapret-test-strategies)
        # Если тесты не нужны, замените .withTestTools на .default
        inputs.zapret-discord-youtube.nixosModules.withTestTools
      ];

      services.zapret-discord-youtube = {
        enable = lib.mkDefault true;
        firewallType = lib.mkDefault "nftables";
        configName = lib.mkDefault "general (ALT11)";
        gameFilter = lib.mkDefault "all";
        youtubeWs = lib.mkDefault "ws-disorder";
        ipv6 = lib.mkDefault false;

        listGeneral = lib.mkDefault [
          # "example.com"
        ];

        listExclude = lib.mkDefault [
          # "ubisoft.com"
        ];

        ipsetExclude = lib.mkDefault [
          # "192.168.1.0/24"
        ];
      };
    };
}
