# ./lib/dev.nix
{ nixpkgs, systems ? [ "x86_64-linux" ] }:
let
  inherit (nixpkgs) lib;
  forAllSystems = lib.genAttrs systems;
  pkgsFor = system: nixpkgs.legacyPackages.${system};

  tooling = pkgs: [
    pkgs.treefmt
    pkgs.nixfmt
    pkgs.deadnix
    pkgs.statix
    pkgs.shfmt
  ];
in
{
  # Команда `nix fmt`
  formatter = forAllSystems (
    system:
    let
      pkgs = pkgsFor system;
    in
    pkgs.writeShellScriptBin "treefmt" ''
      export PATH="${pkgs.lib.makeBinPath (tooling pkgs)}:$PATH"
      exec ${pkgs.treefmt}/bin/treefmt "$@"
    ''
  );

  # Среда разработки `nix develop`
  devShells = forAllSystems (
    system:
    let
      pkgs = pkgsFor system;
    in
    {
      default = pkgs.mkShell {
        packages = (tooling pkgs) ++ [ pkgs.nixd ];
      };
    }
  );

  # Быстрые проверки `nix flake check`
  checks = forAllSystems (
    system:
    let
      pkgs = pkgsFor system;
      src = pkgs.lib.cleanSource ../.;
    in
    {
      formatting = pkgs.runCommand "check-formatting" { nativeBuildInputs = tooling pkgs; } ''
        cp -r ${src} source
        chmod -R u+w source
        cd source
        treefmt --fail-on-change --no-cache
        touch $out
      '';

      deadnix = pkgs.runCommand "check-deadnix" { nativeBuildInputs = [ pkgs.deadnix ]; } ''
        deadnix --fail ${src}/modules ${src}/hosts ${src}/lib ${src}/flake.nix
        touch $out
      '';
    }
  );
}
