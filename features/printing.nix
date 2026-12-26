# features/printing.nix
{ ... }:
{
  flake.modules.nixos.printing =
    { pkgs, ... }:
    {
      # Enable CUPS to print documents.
      services.printing = {
        enable = true;
        browsing = false;
        drivers = [
          pkgs.pantum-driver
        ];
        # openFirewall = true;
        # defaultShared = true;
      };

      services.avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true;
        # publish = {
        #   enable = true;
        #   userServices = true;
        # };
      };

      # Сканирование документов
      hardware.sane = {
        enable = true;
        # Бэкенд для современных МФУ (AirScan / eSCL и WSD по сети и USB)
        extraBackends = [ pkgs.sane-airscan ];
      };

      environment.systemPackages = [
        pkgs.kdePackages.skanpage
        # pkgs.naps2
      ];
    };
}
