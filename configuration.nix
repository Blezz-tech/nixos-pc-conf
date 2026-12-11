# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];

  services.udev.extraRules = ''
    ENV{ID_FS_TYPE}=="btrfs", ENV{UDISKS_IGNORE}="1"
  '';

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  nixpkgs.config.allowUnfree = true; # Allow unfree packages

  nix = {
    optimise.automatic = true;

    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
    settings.auto-optimise-store = true;
    # settings.substituters = [
    #   # "https://cache.nixos.org/"
    # ];
    # settings.trusted-substituters = [
    #   # "https://digitallyinduced.cachix.org"
    # ];
    # settings.trusted-public-keys = [
    #   # "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
    #   # "digitallyinduced.cachix.org-1:y+wQvrnxQ+PdEsCt91rmvv39qRCYzEgGQaldK26hCKE="
    # ];
    settings = {
      # max-jobs = 1;
    };

    gc.automatic = true;
    gc.dates = "daily";
    gc.options = "--delete-older-than 14d";
  };

  networking.hostName = "nixos"; # Define your hostname.

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Moscow";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.

  i18n = {
    supportedLocales = [ "all" ];
    defaultLocale = "ru_RU.UTF-8";

    extraLocaleSettings = {
      LANG = "ru_RU.UTF-8";
      LC_CTYPE = "ru_RU.UTF-8";
      LC_NUMERIC = "ru_RU.UTF-8";
      LC_TIME = "ru_RU.UTF-8";
      LC_COLLATE = "ru_RU.UTF-8";
      LC_MONETARY = "ru_RU.UTF-8";
      LC_MESSAGES = "ru_RU.UTF-8";
      LC_PAPER = "ru_RU.UTF-8";
      LC_NAME = "ru_RU.UTF-8";
      LC_ADDRESS = "ru_RU.UTF-8";
      LC_TELEPHONE = "ru_RU.UTF-8";
      LC_MEASUREMENT = "ru_RU.UTF-8";
      LC_IDENTIFICATION = "ru_RU.UTF-8";
      LC_ALL = "ru_RU.UTF-8";
    };
  };
  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "us";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };

  # Enable Plasma
  services = {
    desktopManager.plasma6.enable = true;

    # Default display manager for Plasma
    displayManager = {
      plasma-login-manager.enable = true;
      autoLogin = {
        enable = false;
        user = "jenya";
      };
    };

    # Optionally enable xserver
    # xserver.enable = true;
  };

  programs.kde-pim.enable = false;

  # Configure keymap in X11
  # services.xserver.xkb.layout = "us";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users = {

    # defaultUserShell = pkgs.zsh;

    users.jenya = {
      isNormalUser = true;
      initialPassword = "12345";
      extraGroups = [
        "networkmanager"
        "wheel"
        "wireshark"
        "scanner"
        "lp"
      ];
      packages = with pkgs; [
        tree
      ];
    };
  };

  programs.zsh.enable = true;

  programs.partition-manager.enable = true;

  # Чтобы не было ошибок
  programs.dconf.enable = true;

  # programs.firefox.enable = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # chromium integration
  programs.chromium.enablePlasmaBrowserIntegration = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    # alacritty

    nixfmt

    xdg-utils
    git
    wget
    curl
    chromium
    vscode
    # wireshark
    pwgen
    keepassxc
    parted
    # kdePackages.yakuake
    # code-cursor
    ntfs3g

    home-manager

    # Аудио видео проигрыватели
    vlc

    # Диспеер раздеов дисков
    kdePackages.partitionmanager

    # Для KDE (Информация о система)
    aha
    clinfo
    # eglinfo
    # glxinfo # mesa-demos
    vulkan-tools
    wayland-utils

    # Для vivaldi
    kdePackages.kdialog
  ];

  fonts.packages = with pkgs; [
    cdrkit

    # nerdfonts
    font-awesome
    # scientifica
    pkgs.ocr-a

    # Шрифты paratype
    paratype-pt-sans
    paratype-pt-mono
    paratype-pt-serif

    # Шрифты terminus
    terminus_font

    # Шрифты noto
    noto-fonts
    noto-fonts-cjk-serif
    noto-fonts-cjk-sans
    noto-fonts-color-emoji

    # Шрифты windows
    corefonts
    vista-fonts

    # Замена шрифтов Windows
    liberation_ttf

    # Mono
    hack-font
  ];

  # nix helper
  programs.nh.enable = true;
  programs.nh.flake = "/home/jenya/media/documents/nixos";

  environment.variables.EDITOR = "nvim";
  environment.variables.IHP_EDITOR = "code --goto";
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh = {
    enable = true;
    ports = [ 22 ];
    settings.PasswordAuthentication = false;
    settings.KbdInteractiveAuthentication = false;
  };

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.11"; # Did you read the comment?

}
