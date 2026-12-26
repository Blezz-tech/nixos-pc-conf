# features/users-pc.nix
{ ... }:
{
  flake.modules.nixos.users-pc =
    {
      pkgs,
      username,
      ...
    }:
    {
      users = {
        users = {
          user = {
            isNormalUser = true;
            extraGroups = [
              "networkmanager"
              "video"
              "audio"
              # "libvirtd"
              "scanner" # Для сканирования
              "lp" # Для печати
            ];
          };
          admin = {
            isNormalUser = true;
            extraGroups = [
              "wheel"
            ];
          };
          ${username} = {
            isNormalUser = true;
            description = username;
            extraGroups = [
              "networkmanager"
              "wheel"
              "video"
              "audio"
              # "libvirtd"
              "corectrl"
              "scanner" # Для сканирования
              "lp" # Для печати
              # config.services.kubo.group
            ];
          };
        };
      };
    };
}
