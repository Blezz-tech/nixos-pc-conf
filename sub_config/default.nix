{ pkgs
, ...
}:
{
  # programs.kdeconnect.enable = true;

  # programs.java.enable = true;

  # services.mysql.enable = true;
  # services.mysql.package = pkgs.mysql84;

  # services.redis.servers."" = {
  #   enable = true;
  # };

  # programs.npm.enable = true;

  programs.nix-ld.enable = false;
  programs.nix-ld.libraries = with pkgs; [
    SDL
    SDL2
    SDL2_image
    SDL2_mixer
    SDL2_ttf
    SDL_image
    SDL_mixer
    SDL_ttf
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    bzip2
    cairo
    cups
    curlWithGnuTls
    dbus
    dbus-glib
    desktop-file-utils
    e2fsprogs
    expat
    flac
    fontconfig
    freeglut
    freetype
    fribidi
    fuse
    fuse3
    gdk-pixbuf
    glew110
    glib
    gmp
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-ugly
    gst_all_1.gstreamer
    gtk2
    harfbuzz
    icu
    keyutils.lib
    libGL
    libGLU
    libappindicator-gtk2
    libcaca
    libcanberra
    libcap
    libclang.lib
    libdbusmenu
    libdrm
    libgcrypt
    libgpg-error
    libidn
    libjack2
    libjpeg
    libmikmod
    libogg
    libpng12
    libpulseaudio
    librsvg
    libsamplerate
    libthai
    libtheora
    libtiff
    libudev0-shim
    libusb1
    libuuid
    libvdpau
    libvorbis
    libvpx
    libxcrypt-legacy
    libxkbcommon
    libxml2
    mesa
    nspr
    nss
    openssl
    p11-kit
    pango
    pixman
    python3
    speex
    stdenv.cc.cc
    tbb
    udev
    vulkan-loader
    wayland
    xorg.libICE
    xorg.libSM
    xorg.libX11
    xorg.libXScrnSaver
    xorg.libXcomposite
    xorg.libXcursor
    xorg.libXdamage
    xorg.libXext
    xorg.libXfixes
    xorg.libXft
    xorg.libXi
    xorg.libXinerama
    xorg.libXmu
    xorg.libXrandr
    xorg.libXrender
    xorg.libXt
    xorg.libXtst
    xorg.libXxf86vm
    xorg.libpciaccess
    xorg.libxcb
    xorg.xcbutil
    xorg.xcbutilimage
    xorg.xcbutilkeysyms
    xorg.xcbutilrenderutil
    xorg.xcbutilwm
    xorg.xkeyboardconfig
    xz
    zlib
  ];

  boot.kernel.sysctl = {
    "net.ipv4.ip_default_ttl" = 65;
  };

  programs.thunderbird = {
    enable = true;
    package = pkgs.thunderbird-latest;
  };


  # xdg_open should work in steam_run this way… well it’s not
  # https://github.com/NixOS/nixpkgs/issues/160923
  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;
  };


  # scanning
  # hardware.sane = {
  #   enable = true;
  #   extraBackends = [
  #     # pkgs.hplipWithPlugin
  #     pkgs.pantum-driver
  #     pkgs.samsung-unified-linux-driver
  #   ];
  # };


  # Enable CUPS to print documents.
  # services.avahi = {
  #   enable = true;
  #   nssmdns4 = true;
  #   publish = {
  #     enable = true;
  #     addresses = true;
  #     userServices = true;
  #   };
  #   # openFirewall = true;
  # };

  services.printing = {
    enable = true;
    drivers = [
      pkgs.foomatic-db
      pkgs.ghostscript
      pkgs.foomatic-filters

      pkgs.gutenprint # — Drivers for many different printers from many different vendors.
      pkgs.gutenprintBin # — Additional, binary-only drivers for some printers.
      # pkgs.hplipWithPlugin # — Drivers for HP printers, with the proprietary plugin. Use NIXPKGS_ALLOW_UNFREE=1 nix-shell -p hplipWithPlugin --run 'sudo -E hp-setup' to add the printer, regular CUPS UI doesn't seem to work.
      pkgs.postscript-lexmark # — Postscript drivers for Lexmark
      # pkgs.samsung-unified-linux-driver # — Proprietary Samsung Drivers
      # pkgs.splix # — Drivers for printers supporting SPL (Samsung Printer Language).
      # pkgs.brlaser # — Drivers for some Brother printers
      # pkgs.brgenml1lpr #  — Generic drivers for more Brother printers [1]
      # pkgs.brgenml1cupswrapper  # — Generic drivers for more Brother printers [1]
      # pkgs.cnijfilter2 # — Drivers for some Canon Pixma devices (Proprietary driver)
      pkgs.pantum-driver

      pkgs.cups-filters
      pkgs.cups-browsed
    ];
  };

  services.system-config-printer.enable = true;
  programs.system-config-printer.enable = true;



  # programs.steam = {
  #   enable = true;
  #   gamescopeSession.enable = true;
  #   remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
  #   dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
  # };

  # programs.wireshark.enable = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    # alacritty

    xdg-utils
    git
    wget
    curl
    chromium
    firefox
    vscode
    # wireshark
    pwgen
    keepassxc
    parted
    # kdePackages.yakuake
    # code-cursor
    ntfs3g

    home-manager

    steam-run
    # lutris
    recoll
    fsearch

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


  environment.variables.EDITOR = "nvim";
  environment.variables.IHP_EDITOR = "code --goto";
  environment.sessionVariables.NIXOS_OZONE_WL = "1";



  # nixpkgs.overlays = [
  #   (final: prev: {
  #     kdePackages = prev.kdePackages.overrideScope (
  #       kdeFinal: kdePrev: {
  #         # https://old.reddit.com/r/NixOS/comments/1pdtc3v/kde_plasma_is_slow_compared_to_any_other_distro/
  #         # https://github.com/NixOS/nixpkgs/issues/126590#issuecomment-3194531220
  #         plasma-workspace =
  #           let
  #             # the package we want to override
  #             basePkg = kdePrev.plasma-workspace;
  #             # a helper package that merges all the XDG_DATA_DIRS into a single directory
  #             xdgdataPkg = final.stdenv.mkDerivation {
  #               name = "${basePkg.name}-xdgdata";
  #               buildInputs = [ basePkg ];
  #               dontUnpack = true;
  #               dontFixup = true;
  #               dontWrapQtApps = true;
  #               installPhase = ''
  #                 mkdir -p $out/share
  #                 ( IFS=:
  #                   for DIR in $XDG_DATA_DIRS; do
  #                     if [[ -d "$DIR" ]]; then
  #                       ${prev.lib.getExe prev.lndir} -silent "$DIR" $out
  #                     fi
  #                   done
  #                 )
  #               '';
  #             };
  #             # undo the XDG_DATA_DIRS injection that is usually done in the qt wrapper
  #             # script and instead inject the path of the above helper package
  #             derivedPkg = basePkg.overrideAttrs {
  #               preFixup = ''
  #                 for index in "''${!qtWrapperArgs[@]}"; do
  #                   if [[ ''${qtWrapperArgs[$((index+0))]} == "--prefix" ]] && [[ ''${qtWrapperArgs[$((index+1))]} == "XDG_DATA_DIRS" ]]; then
  #                     unset -v "qtWrapperArgs[$((index+0))]"
  #                     unset -v "qtWrapperArgs[$((index+1))]"
  #                     unset -v "qtWrapperArgs[$((index+2))]"
  #                     unset -v "qtWrapperArgs[$((index+3))]"
  #                   fi
  #                 done
  #                 qtWrapperArgs=("''${qtWrapperArgs[@]}")
  #                 qtWrapperArgs+=(--prefix XDG_DATA_DIRS : "${xdgdataPkg}/share")
  #                 qtWrapperArgs+=(--prefix XDG_DATA_DIRS : "$out/share")
  #               '';
  #             };
  #           in
  #           derivedPkg;
  #       }
  #     );
  #   })
  # ];
}
