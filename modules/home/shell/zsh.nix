{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    initContent = ''
      # Возращение НОРМАЛЬНОГО поведения в zsh для Ctrl + Arrow Left/Right
      bindkey "^[[1;5C" forward-word
      bindkey "^[[1;5D" backward-word

      sops-edit() {
        SOPS_AGE_KEY=$(age -d ~/.config/sops/age/keys.txt.age) sops "$@"
      }
    '';

    oh-my-zsh = {
      enable = false;
      plugins = [ "git" "sudo" ];
      theme = "agnoster";
    };
  };

  # programs.bash = {
  #   enable = true;
  #   enableCompletion = true;
  #   # # TODO add your cusotm bashrc here
  #   # bashrcExtra = ''
  #   #   export PATH="$PATH:$HOME/bin:$HOME/.local/bin:$HOME/go/bin"
  #   # '';

  # };

  # set some aliases, feel free to add more or remove some
  home.shellAliases = {
    myErrors = "journalctl -p 3 -xb";

    myDeleteSystem = "sudo nix profile wipe-history --profile /nix/var/nix/profiles/system";
    myDeleteHome = "nix profile wipe-history --profile ~/.local/state/nix/profiles/home-manager";
    myDeleteAll = "myDeleteSystem ; myDeleteHome";

    myClear = ''
      sudo nix store gc
      sudo nix store optimise
    '';
    myClearHistory = ''
      sudo journalctl --rotate
      sudo journalctl --vacuum-time=1s
    '';
    myPasswordGenerator = "pwgen -c 30";

    Desktop = "cd ~/media/desktop";
    Downloads = "cd ~/downloads";
    Images = "cd ~/media/images";
    Documents = "cd ~/media/documents";
    Videos = "cd ~/media/videos";
    Music = "cd ~/media/music";
    # Public   = "~/media/public";
    # Template = "~/media/templates";
  };
}
