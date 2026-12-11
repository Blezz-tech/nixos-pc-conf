{ inputs, username }:

hostName: extraModules:
inputs.nixpkgs.lib.nixosSystem {
  specialArgs = { inherit inputs username hostName; };
  modules = [
    inputs.disko.nixosModules.disko
    inputs.preservation.nixosModules.default
    inputs.home-manager.nixosModules.home-manager
    {
      networking.hostName = hostName;
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "backup";
        extraSpecialArgs = { inherit inputs username hostName; };
      };
    }
    ../modules
    ../hosts/${hostName}
    ../hosts/${hostName}/preservations.nix
    ../hosts/${hostName}/disko.nix
  ]
  ++ extraModules;
}
