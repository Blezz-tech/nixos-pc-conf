{ ... }:
{
  flake.modules.nixos.editor =
    { pkgs, ... }:
    {
      # Редактор по умолчанию для всего, что смотрит на $EDITOR (git, sudoedit, mc)
      environment.variables.EDITOR = "nvim";

      # Убеждаемся, что сам бинарник nvim установлен в системе
      environment.systemPackages = [ pkgs.neovim ];
    };

  # Опционально: дублируем в пользовательскую сессию Home Manager,
  # чтобы переменная гарантированно подхватывалась в GUI/пользовательских юнитах
  flake.modules.homeManager.editor = {
    home.sessionVariables.EDITOR = "nvim";
  };
}
