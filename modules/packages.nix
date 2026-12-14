{ pkgs, ... }:
{
  # Claude Code, Obsidian, Spotify and the 1Password CLI are unfree.
  nixpkgs.config.allowUnfree = true;

  # The 1Password CLI (op). The module installs it to /usr/local/bin/op,
  # the only location the 1Password app accepts for desktop integration.
  programs._1password.enable = true;

  environment.systemPackages = with pkgs; [
    # From nixpkgs, not a cask. Its updater is disabled in system.nix.
    iterm2

    awscli2
    claude-code
    gh
    go
    obsidian
    spotify
    tmux
    vim
  ];
}
