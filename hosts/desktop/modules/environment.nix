{ pkgs, ... }: {
  # Редактор по умолчанию для всего, что смотрит на $EDITOR (git, sudoedit, mc)
  environment.variables.EDITOR = "nvim";

}
