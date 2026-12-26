# features/libvirt.nix
{ ... }:
{
  flake.modules.nixos.libvirt =
    { pkgs, username, ... }:
    {
      virtualisation.libvirtd = {
        enable = true;
        qemu.vhostUserPackages = with pkgs; [ virtiofsd ];
      };

      programs.virt-manager.enable = true;

      # Сразу даём пользователю права на управление виртуальными машинами
      users.users.${username}.extraGroups = [ "libvirtd" ];
    };
}
