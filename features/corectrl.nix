# features/corectrl.nix
{ ... }:
{
  flake.modules.nixos.corectrl =
    { username, ... }:
    {
      # Разгон и управление вентиляторами для AMD GPU
      programs.corectrl.enable = true;
      users.users.${username}.extraGroups = [ "corectrl" ];
    };
}
