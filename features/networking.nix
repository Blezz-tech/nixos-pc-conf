# features/networking.nix
{ ... }:
{
  flake.modules.nixos.networking-pc =
    { hostName, ... }:
    {
      networking = {
        inherit hostName;
        nftables.enable = true;
        networkmanager.enable = true;

        firewall = {
          enable = true;

          # Порты syncthing (22000/tcp+udp — обмен, 21027/udp — обнаружение)
          allowedTCPPorts = [ 22000 ];
          allowedUDPPorts = [
            22000
            21027
          ];
        };

        extraHosts = ''
          127.0.0.1 mc.yandex.ru
        '';
      };
    };

  flake.modules.nixos.networking-laptop = {
    networking = {
      networkmanager.enable = true;
      firewall = {
        enable = true;
        # allowedTCPPorts = [ ];
        # allowedUDPPorts = [ ];
      };

    };
  };
}
