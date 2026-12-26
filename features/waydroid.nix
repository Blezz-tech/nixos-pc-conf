# features/waydroid.nix
{ ... }:
{
  flake.modules.nixos.waydroid =
    { pkgs, ... }:
    {
      # Эмулятор Android
      virtualisation.waydroid = {
        enable = true;
        package = pkgs.waydroid-nftables;
      };
    };
}
