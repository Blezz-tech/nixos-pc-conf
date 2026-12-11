{ inputs, ... }: {
  imports = [
    inputs.plasma-manager.homeModules.plasma-manager
    ./programs
    ./shell
    ./XDG
    # ./fcitx5
    ./plasma.nix
  ];

  home.username = "jenya";
  home.homeDirectory = "/home/jenya";
  home.stateVersion = "26.11";

  programs.home-manager.enable = true;
}
