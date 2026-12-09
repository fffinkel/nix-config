{ pkgs, ... }:
{
  # Spotify is unfree.
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    # From nixpkgs, not a cask. Its updater is disabled in system.nix.
    iterm2

    gh
    spotify
    tmux
    vim
  ];
}
