# features/nix.nix
{ ... }:
{
  flake.modules.nixos.nix = {
    nixpkgs.config.allowUnfree = true;

    nix = {
      optimise.automatic = true;

      settings = {
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        auto-optimise-store = true;
        # substituters = [
        #   "https://cache.nixos.org/"
        # ];
        # trusted-substituters = [
        #   "https://digitallyinduced.cachix.org"
        #   "https://ezkea.cachix.org"
        #   "https://cache.iog.io" # haskell.nix
        #   "https://ghc-nix.cachix.org" # GHC
        # ];
        # trusted-public-keys = [
        #   "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        #   "digitallyinduced.cachix.org-1:y+wQvrnxQ+PdEsCt91rmvv39qRCYzEgGQaldK26hCKE="
        #   "ezkea.cachix.org-1:ioBmUbJTZIKsHmWWXPe1FSFbeVe+afhfgqgTSNd34eI="
        #   "hydra.iohk.io:f/Ea+s+dFdN+3Y/G+FDgSq+a5NEWhJGzdjvKNGv0/EQ=" # haskell.nix
        #   "ghc-nix.cachix.org-1:ziC/I4BPqeA4VbtOFpFpu6D1t6ymFvRWke/lc2+qjcg=" # GHC
        # ];
        # max-jobs = 1;
      };

      gc = {
        automatic = true;
        dates = "daily";
        options = "--delete-older-than 14d";
      };
    };
  };
}
