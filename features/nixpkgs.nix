# features/nixpkgs.nix
{ ... }:
{
  flake.modules.nixos.nixpkgs = {
    # Несвободные пакеты: steam, vscode, chromium-кодеки, davinci-resolve и прочее
    nixpkgs.config.allowUnfree = true;
  };
}
