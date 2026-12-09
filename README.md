# nix-config

Personal macOS configuration for an Apple Silicon Mac, built with
[nix-darwin](https://github.com/nix-darwin/nix-darwin) and
[home-manager](https://github.com/nix-community/home-manager). The
configuration is named `mac`. It sets up the user who runs it.

## Read before running

Applying this changes system files as root. Read the modules first.

- **It runs under `sudo`.** `darwin-rebuild switch` refuses to run as a normal
  user. It changes the system outside your home directory, including `/etc`
  and `/opt/homebrew`.
- **It replaces files in `/etc`.** nix-darwin takes over `/etc/zshrc`,
  `/etc/zshenv`, `/etc/zprofile`, `/etc/bashrc` and others. If one of them has
  content nix-darwin does not recognize, activation stops and asks you to
  rename it to `<file>.before-nix-darwin`. Check the file for settings you
  still need before you rename it.
- **It does not manage Nix itself.** `nix.enable = false` in
  `modules/system.nix` leaves `/etc/nix/nix.conf`, the Nix daemon, and Nix
  upgrades to whatever installed Nix. To turn on flakes for your user,
  home-manager writes `~/.config/nix/nix.conf`. If that file already exists
  with other content, activation stops.
- **Leave `homebrew.onActivation.cleanup` at `"none"`.** `"uninstall"` and
  `"zap"` remove every Homebrew formula and cask that is not listed in
  `modules/homebrew.nix`, and `"zap"` also deletes the files that belong to
  each removed cask. Once the config lists any `homebrew.masApps`, Homebrew
  also runs `mas uninstall` on every Mac App Store app that is not listed.
- **A cask will not install over an app that is already there.** If
  `/Applications` holds a copy that Homebrew did not install, `brew` stops
  with "It seems there is already an App at ...". Delete that copy first.
- **It takes over an existing Homebrew.** `nix-homebrew.autoMigrate = true` in
  `modules/homebrew.nix` lets nix-homebrew delete Homebrew's own files and
  `.git` from `/opt/homebrew` and replace them with the copy pinned in
  `flake.lock`. Taps and installed packages stay.

## Bootstrap

Install Nix first. Then, from the repo root, as the user you want set up:

```sh
sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake .#mac --impure
```

`--impure` is required. It lets the flake read your username from the
environment: `SUDO_USER` under `sudo`, otherwise `USER`. Without it the build
stops with "Cannot tell which user to configure".

If Nix reports that `nix-command` or `flakes` is disabled, add
`--extra-experimental-features 'nix-command flakes'` right after `nix`.

After the first switch, apply changes with the command below. It turns on
flakes itself.

```sh
sudo darwin-rebuild switch --flake .#mac --impure
```

## Layout

- `flake.nix`: inputs, the username lookup, and the `mac` configuration.
- `modules/system.nix`: system settings and the activation script.
- `modules/packages.nix`: packages from nixpkgs.
- `modules/homebrew.nix`: Homebrew itself and its casks.
- `modules/home.nix`: home-manager settings for the user.

## Where apps come from, and why

Apps come from nixpkgs unless there is a reason to use Homebrew.

- **iTerm2 comes from nixpkgs.** The Nix store is read-only, so iTerm2's
  built-in updater cannot replace the app. `modules/system.nix` turns the
  update check off with
  `defaults write com.googlecode.iterm2 SUEnableAutomaticChecks -bool false`.
- **Spotify comes from nixpkgs.** It is unfree, so `modules/packages.nix` sets
  `nixpkgs.config.allowUnfree = true`. nix-darwin copies nixpkgs apps to
  `/Applications/Nix Apps`.
- **Rectangle comes from a Homebrew cask.** nixpkgs builds Rectangle from
  source, and the result is ad-hoc signed. macOS then revokes its
  Accessibility permission on every rebuild.
- **Nudge Lamp comes from a Homebrew cask** because nixpkgs has no package for
  it. It lives in a third-party tap, so the config names it in full
  (`yoshimoriryu/tap/nudge-lamp`). Homebrew then trusts that one cask and not
  the whole tap.
- **[mac-app-util](https://github.com/hraban/mac-app-util) is loaded** for both
  nix-darwin and home-manager so Spotlight indexes apps that live in the Nix
  store.

## License

MIT. See [LICENSE](LICENSE).
