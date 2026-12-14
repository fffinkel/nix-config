{ pkgs, ... }:
{
  # Claude Code, Obsidian and Spotify are unfree.
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    # From nixpkgs, not a cask. Its updater is disabled in system.nix.
    iterm2

    claude-code
    gh
    go
    obsidian
    spotify
    tmux
    vim
  ];
}
