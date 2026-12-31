{ config, inputs, ... }:
let
  username = "jenya";
  lib = inputs.nixpkgs.lib;

  # Оставляем временно для старых модулей, пока не перенесёте их в features/
  libx.allModules =
    dir:
    lib.filter (path: lib.hasSuffix ".nix" (toString path) && baseNameOf path != "default.nix") (
      lib.filesystem.listFilesRecursive dir
    );

  mkHost = import ../lib/mkHost.nix { inherit inputs username libx; };

  # Ссылки на новые модули из папки features/
  nixosFeatures = config.flake.modules.nixos;
  hmFeatures = config.flake.modules.homeManager;
in
{
  flake.nixosConfigurations = {
    desktop = mkHost "desktop" [
      # inputs.zapret-discord-youtube.nixosModules.withTestTools # раскомментируйте input в flake.nix, если нужно
      nixosFeatures.nix
      nixosFeatures.nh
      nixosFeatures.networking-pc
      nixosFeatures.plasma
      nixosFeatures.bluetooth
      nixosFeatures.pipewire
      nixosFeatures.fonts
      nixosFeatures.fonts-extra
      nixosFeatures.proxy-suite
      # nixosFeatures.zapret-discord-youtube
      nixosFeatures.locale
      nixosFeatures.locale-ru
      nixosFeatures.nix-ld
      nixosFeatures.gaming
      nixosFeatures.psd
      nixosFeatures.fwupd
      nixosFeatures.podman
      nixosFeatures.console
      nixosFeatures.chromium
      nixosFeatures.desktop-utils
      nixosFeatures.corectrl
      nixosFeatures.gnupg
      nixosFeatures.nixpkgs
      nixosFeatures.boot
      nixosFeatures.zsh
      nixosFeatures.users-pc
      nixosFeatures.yubikey
      nixosFeatures.editor
      nixosFeatures.sops-nix
      # nixosFeatures.printing # временно выключено
      # nixosFeatures.mtr # временно выключено
      # nixosFeatures.waydroid # временно выключено
      # nixosFeatures.libvirt # временно выключено
      # nixosFeatures.opentabletdriver # временно выключено
      # nixosFeatures.firefox # временно выключено
      {
        home-manager.users.${username}.imports = [
          # hmFeatures.plasma
          hmFeatures.home
          hmFeatures.podman
          hmFeatures.yubikey
          hmFeatures.editor
        ];
      }
    ];

    laptop = mkHost "laptop" [
      nixosFeatures.nix
      nixosFeatures.nh
      nixosFeatures.networking-laptop
      nixosFeatures.plasma
      nixosFeatures.bluetooth
      nixosFeatures.pipewire
      nixosFeatures.fonts
      nixosFeatures.proxy-suite
      nixosFeatures.locale
      nixosFeatures.locale-ru
      nixosFeatures.openssh
      nixosFeatures.fwupd
      nixosFeatures.podman
      nixosFeatures.zsh
      {
        home-manager.users.${username}.imports = [
          hmFeatures.plasma-manager
          hmFeatures.podman
        ];
      }
    ];
  };
}
