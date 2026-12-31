# features/sops-nix.nix
{ inputs, ... }:
{
  flake.modules.nixos.sops-nix = {
    imports = [
      inputs.sops-nix.nixosModules.sops
    ];

    sops = {
      # defaultSopsFile = ../secrets/common.yml;
      age.keyFile = "/var/lib/sops-nix/key.txt";
      secrets = {
        "yubikey/u2f_keys" = {
          sopsFile = ../secrets/hosts/pc.yml;
          mode = "0444";
        };
      };
    };
  };
}
