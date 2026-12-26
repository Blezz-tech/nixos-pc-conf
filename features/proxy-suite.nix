# features/proxy-suite.nix
{ inputs, ... }:
{
  flake.modules.nixos.proxy-suite =
    { username, ... }:
    {
      imports = [
        inputs.proxy-suite.nixosModules.default
      ];

      services.proxy-suite = {
        enable = true;
        gui.enable = true;

        zapret = {
          enable = true;
          engine = "zapret2";
          zapret2 = {
            strategySource = "z2k";
            # domains = [ "rutracker.org" ];
          };
          # zapret-discord-youtube = {
          #   configName = "general(ALT11)";
          #   domains = [
          #     "rutracker.org"
          #     "protondb.com"
          #     "www.protondb.com"
          #     "steamdb.info"
          #     "click.redditmail.com"
          #     "forgejo.org"
          #     # "discovery-announce-v4.syncthing.net"
          #     # "relays.syncthing.net"
          #     # "forum.syncthing.net"
          #   ];
          # };
        };

        tgWsProxy = {
          enable = true;
          # Секрет лежит в домашнем каталоге вручную: в репозиторий он не попадает.
          # TODO: переехать на sops-nix
          secretFile = "/home/${username}/tg-ws-proxy-secret";
        };
      };
    };
}
