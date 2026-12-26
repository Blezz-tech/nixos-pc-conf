# features/podman.nix
{ ... }:
{
  # 1. Системная часть (подключается через nixosFeatures.podman)
  flake.modules.nixos.podman =
    { pkgs, ... }:
    {
      virtualisation.containers.enable = true;
      virtualisation = {
        podman = {
          enable = true;
          # dockerCompat = true;
          defaultNetwork.settings.dns_enabled = true;
        };
      };

      # Useful other development tools
      environment.systemPackages = with pkgs; [
        dive # look into docker image layers
        podman-tui # status of containers in the terminal
        # docker-compose # start group of containers for dev
        podman-compose # start group of containers for dev
        podman-desktop
      ];
    };

  # 2. Пользовательская часть (подключается через hmFeatures.podman)
  flake.modules.homeManager.podman = {
    home.sessionVariables = {
      DOCKER_HOST = "unix://\${XDG_RUNTIME_DIR}/podman/podman.sock";
    };
  };
}
