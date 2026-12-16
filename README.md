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

### Git identities

On a fresh Mac, copy [the example](home/.config/git/gitconfig.example) to `~/.gitconfig`
and adjust the directory rules. Create the referenced files under
`~/.config/git/identities/`, each with its own `user.name` and `user.email`.
Keep these files private. If you already have a `~/.gitconfig`, merge the rules
and remove any unconditional name and email.

Keep `~/.gitconfig` in place so `git config --global` writes there. To see the
shared settings in `~/.config/git/config` and the matching private rules together,
run `git config list --show-origin` inside a checkout without `--global`.

Commits require a matching identity or a repository-specific override. Verify
the result with `git var GIT_AUTHOR_IDENT` and `git var GIT_COMMITTER_IDENT`.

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

Hold Caps Lock and press `J` to test opening Rex.

After Homebrew upgrades `skhd-zig`, run `/Applications/skhd.app/Contents/MacOS/skhd --start-service`. If the service is enabled but stuck waiting for respawn, refresh the LaunchAgent registration. An ordinary restart preserves the stale registration.

```sh
/Applications/skhd.app/Contents/MacOS/skhd --uninstall-service
/Applications/skhd.app/Contents/MacOS/skhd --start-service
/Applications/skhd.app/Contents/MacOS/skhd --status
```

If shortcuts fail, run `skhd --status` from a normal terminal. If the driver application or HID daemon is missing, run `/Applications/skhd.app/Contents/MacOS/skhd --install-dext`, then repeat activation and service restarts. Use `skhd --grabber-status` for detailed diagnostics.

### Rectangle

On a fresh Mac, open Rectangle and grant Accessibility permission.

After editing `home/.config/rectangle/RectangleConfig.json`, run `./rebuild.sh`, then quit and reopen Rectangle. It [imports the staged settings on launch](https://github.com/rxhanson/Rectangle#import--export-json-config). To preserve changes made in Rectangle's UI, export them and replace the repository JSON; the next rebuild reapplies that file.

### Neovim

Let plugins finish installing on first launch, then run `:LazyHealth`.

In a mise-managed Go project, run `mise install` once. Zsh activates the project toolchain when you enter the directory, so you can launch `nvim` directly.

## Terminal shortcuts

Run `oc` in Zsh to launch OpenCode in the terminal.

## Attribution and license

Adapted from [Kun Chen's dotfiles](https://github.com/kunchenguid/dotfiles). Licensed under [MIT No Attribution](LICENSE).
