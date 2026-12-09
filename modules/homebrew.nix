{ username, ... }:
{
  # Installs Homebrew itself.
  nix-homebrew = {
    enable = true;
    user = username;

    # Replace an existing Homebrew in /opt/homebrew. Taps and installed
    # packages are kept.
    autoMigrate = true;
  };

  homebrew = {
    enable = true;

    # Keep "none". "uninstall" and "zap" remove every formula and cask not
    # listed here. Once any masApps are listed, they also remove every other
    # Mac App Store app.
    onActivation.cleanup = "none";

    # Prefer nixpkgs (packages.nix). Only apps that cannot come from there
    # belong here.
    casks = [
      # The nixpkgs build is ad-hoc signed, so macOS revokes its Accessibility
      # permission on every rebuild. The cask is signed by the developer.
      "rectangle"

      # nixpkgs' todoist-electron is Linux-only.
      "todoist-app"

      # Not in nixpkgs. From a third-party tap. The full name makes Homebrew
      # trust this one cask, not the whole tap.
      "yoshimoriryu/tap/nudge-lamp"
    ];
  };
}
