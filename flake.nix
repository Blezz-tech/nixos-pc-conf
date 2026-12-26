{
  description = "Jenya NixOS Flake Configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    preservation.url = "github:nix-community/preservation";

    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    proxy-suite.url = "github:FUFSoB/proxy-suite-flake";
    proxy-suite.inputs.nixpkgs.follows = "nixpkgs";

    # zapret-discord-youtube.url = "github:kartavkun/zapret-discord-youtube";
    # zapret-discord-youtube.inputs.nixpkgs.follows = "nixpkgs";

    plasma-manager.url = "github:nix-community/plasma-manager";
    plasma-manager.inputs.nixpkgs.follows = "nixpkgs";
    plasma-manager.inputs.home-manager.follows = "home-manager";

    # nixvim.url = "github:nix-community/nixvim";
    # nixvim.inputs.nixpkgs.follows = "nixpkgs";

    # nvf.url = "github:notashelf/nvf";
    # nvf.inputs.nixpkgs.follows = "nixpkgs";

    # nur.url = "github:nix-community/NUR";
    # nur.inputs.nixpkgs.follows = "nixpkgs";
  };
  outputs =
    {
      self,
      nixpkgs,
      ...
    }@inputs:
    let
      username = "jenya";
      lib = nixpkgs.lib;
      libx.allModules =
        dir:
        lib.filter (path: lib.hasSuffix ".nix" (toString path) && baseNameOf path != "default.nix") (
          lib.filesystem.listFilesRecursive dir
        );
      mkHost = import ./lib/mkHost.nix { inherit inputs username libx; };
    in
    {
      nixosConfigurations = {
        desktop = mkHost "desktop" [
          inputs.zapret-discord-youtube.nixosModules.withTestTools
          inputs.proxy-suite.nixosModules.default
        ];
        laptop = mkHost "laptop" [
          inputs.proxy-suite.nixosModules.default
         ];
      };
    };
}
