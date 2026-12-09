{ ... }:
{
  # Turn on flakes for this user. The system nix.conf is not managed here
  # (nix.enable = false in system.nix), so use the per-user file.
  xdg.configFile."nix/nix.conf".text = ''
    experimental-features = nix-command flakes
  '';

  # Do not change after the first switch. It pins home-manager's defaults.
  home.stateVersion = "26.11";
}
