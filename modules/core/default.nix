{ lib, ... }:
{
  imports = [
    ./locale.nix
    ./network.nix
    ./nix.nix
    ./packages.nix
    ./users.nix
    ./firewall.nix
  ];

  options.mySystem.core = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Базовые настройки системы (Nix, локали, сеть, пользователь)";
    };
  };
}
