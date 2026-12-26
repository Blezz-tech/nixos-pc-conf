# features/boot.nix
{ ... }:
{
  flake.modules.nixos.boot = {
    # bootloader
    boot.loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
  };
}
