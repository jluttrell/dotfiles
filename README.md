# dotfiles

Personal dotfiles for Apple Silicon macOS, managed with nix-darwin and Home Manager.

## Setup

Sign in to the App Store before bootstrapping so the declared App Store apps can install.

```sh
git clone https://github.com/jo3luttrell/dotfiles.git
cd dotfiles
./bootstrap.sh
```

The script installs Nix if needed, links the checkout at `~/.dotfiles`, and applies the configuration. It offers to update the username in `flake.nix` if it differs from your macOS account. Conflicting unmanaged shell files are backed up with a `.backup` suffix.

## Applying changes

```sh
./rebuild.sh
```

Rebuild after editing Nix files. Files under `home/` are linked into the home directory, so edits take effect when the relevant application reloads its configuration. Rectangle requires the extra import step below.

To validate without applying:

```sh
nix flake check --no-build
nix build .#darwinConfigurations.mac.system --dry-run
```

Removing a Homebrew declaration does not uninstall the package. For casks, also run `brew uninstall --cask <cask-name>`.

## Manual setup and exceptions

### Rex beta

While Rex is in beta, install the macOS app manually from [Superlogical's installation page](https://www.superlogical.com/rex/docs/installation). Request an invite if needed, then sign in with Discord to download it. Place `Rex Beta.app` in `/Applications` and open it once before using the Caps Lock + `J` shortcut.

After Rex's official release, move installation into `homebrew.casks` in `configuration.nix` and update the shortcut for the released app's name.

### Application shortcuts

The Caps Lock shortcut layer needs one-time service registration and macOS permissions. Start skhd and approve the administrator prompt:

```sh
/Applications/skhd.app/Contents/MacOS/skhd --start-service
```

Use the application path for initial registration; the Homebrew `skhd` symlink cannot locate the bundled LaunchAgent. Then activate the installed keyboard driver:

```sh
/Applications/.Karabiner-VirtualHIDDevice-Manager.app/Contents/MacOS/Karabiner-VirtualHIDDevice-Manager activate
```

In System Settings:

1. Under **General > Login Items & Extensions > Driver Extensions**, enable `org.pqrs.Karabiner-DriverKit-VirtualHIDDevice`.
2. Under **Privacy & Security > Accessibility**, enable `skhd`. If absent, add `/Applications/skhd.app`.
3. Allow Input Monitoring if macOS prompts for it.

Restart the services:

```sh
sudo launchctl kickstart -k system/org.pqrs.service.daemon.Karabiner-VirtualHIDDevice-Daemon
sudo launchctl kickstart -k system/com.jackielii.skhd.grabber
/Applications/skhd.app/Contents/MacOS/skhd --restart-service
```

Hold Caps Lock and press `J` to test opening Rex Beta.

If shortcuts fail, run `skhd --status` from a normal terminal. If the driver application or HID daemon is missing, run `/Applications/skhd.app/Contents/MacOS/skhd --install-dext`, then repeat activation and service restarts. Use `skhd --grabber-status` for detailed diagnostics.

### Rectangle

On a fresh Mac, open Rectangle and grant Accessibility permission.

After editing `home/.config/rectangle/RectangleConfig.json`, run `./rebuild.sh`, then quit and reopen Rectangle. It [imports the staged settings on launch](https://github.com/rxhanson/Rectangle#import--export-json-config). To preserve changes made in Rectangle's UI, export them and replace the repository JSON; the next rebuild reapplies that file.

### Neovim

Let plugins finish installing on first launch, then run `:LazyHealth`.

## Attribution and license

Adapted from [Kun Chen's dotfiles](https://github.com/kunchenguid/dotfiles). Licensed under [MIT No Attribution](LICENSE).
