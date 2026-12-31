# features/hm/home.nix
{ ... }:
{
  flake.modules.homeManager.home =
    {
      username,
      ...
    }:
    {
      home = {
        username = "${username}";
        homeDirectory = "/home/${username}";
        stateVersion = "26.05";
      };

      # Let home Manager install and manage itself.
      programs.home-manager.enable = true;
    };
}
