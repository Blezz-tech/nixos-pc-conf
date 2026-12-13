{
  pkgs,
  username,
  ...
}:
{
  programs.zsh.enable = true;

  users = {
    defaultUserShell = pkgs.zsh;

    users.user = {
      isNormalUser = true;
    };

    users.admin = {
      isNormalUser = true;
      extraGroups = [
        "wheel"
      ];
    };

    users.${username} = {
      isNormalUser = true;
      description = username;
      extraGroups = [
        "networkmanager"
        "wheel"
        "video"
        "audio"
        "libvirtd"
        "corectrl"
        "scanner" # Для сканирования
        "lp" # Для печати
        # config.services.kubo.group
      ];
    };
  };
}
