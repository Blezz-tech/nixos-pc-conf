# features/networking-laptop.nix
{ ... }:
{
  flake.modules.nixos.networking-laptop = {
    networking.firewall = {
      enable = true;
      # allowedTCPPorts = [ ];
      # allowedUDPPorts = [ ];
    };
  };
}
