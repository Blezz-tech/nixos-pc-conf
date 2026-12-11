{ inputs, username }:

hostName: extraModules:
inputs.nixpkgs.lib.nixosSystem {
  specialArgs = { inherit inputs username hostName; };
  modules = [
    inputs.disko.nixosModules.disko
    inputs.preservation.nixosModules.default

    ../hosts/${hostName}
    ../hosts/${hostName}/preservations.nix
    ../hosts/${hostName}/disko.nix
    inputs.home-manager.nixosModules.home-manager
    {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "backup";
        users.${username} = import ../home;
        extraSpecialArgs = { inherit inputs username hostName; };
      };
    }
  ]
  ++ extraModules;
}
