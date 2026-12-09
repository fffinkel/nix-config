{ username, ... }:
{
  nixpkgs.hostPlatform = "aarch64-darwin";

  # Leave the Nix install alone: nix.conf, the daemon, and upgrades stay with
  # whatever installed Nix. Other nix.* options have no effect while this is
  # off. Flakes are turned on per user in home.nix.
  nix.enable = false;

  system.primaryUser = username;
  users.users.${username}.home = "/Users/${username}";

  # iTerm2 lives in the read-only Nix store, so its Sparkle updater cannot
  # replace it. Turn the update check off. Activation runs as root, so run
  # `defaults` as the user to write to their preferences.
  system.activationScripts.postActivation.text = ''
    launchctl asuser "$(id -u -- ${username})" sudo --user=${username} -- \
      defaults write com.googlecode.iterm2 SUEnableAutomaticChecks -bool false
  '';

  # Do not change after the first switch. It pins nix-darwin's defaults.
  system.stateVersion = 7;
}
