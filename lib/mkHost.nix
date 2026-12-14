{ inputs, username, libx }:

hostName: extraModules:
inputs.nixpkgs.lib.nixosSystem {
  specialArgs = { inherit inputs username hostName libx; };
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
        extraSpecialArgs = { inherit inputs username hostName libx; };
      };
    }
    ../modules
    ../hosts/${hostName}
  ]
  ++ extraModules;
}
