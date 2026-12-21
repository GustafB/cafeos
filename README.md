# cafeos

A flake that targets a **full NixOS desktop** (Hyprland), a **headless WSL**
install and a **Mac** (nix-darwin) from one repo. The shell, dev and git layer
is shared by every host; each OS brings its own system and desktop layer.

## How it works

Every host imports the *same* module set. Each host carries a
`hosts/<host>/variables.nix` whose `gui` flag drives a feature toggle:

- `gui = true` &rarr; full desktop: Hyprland, waybar, rofi, audio (pipewire),
  graphics, bluetooth, fonts, greetd, 1Password GUI, virtualisation, …
- `gui = false` &rarr; only the portable bits take effect: locale, nix settings,
  zsh, ssh, openssh, garbage collection, and the shared home-manager shell/dev
  config (git, neovim, starship, fzf, …).

The toggle is read as the `vars` argument (passed through `specialArgs` /
`home-manager.extraSpecialArgs` from `flake.nix`):

- System modules gate their config with `lib.mkIf vars.gui { … }`.
- Home modules pull GUI modules in via `lib.optionals vars.gui [ … ]`
  (see `hosts/<host>/home.nix` &rarr; `home/modules/desktop`).

### macOS

The Mac is built with [nix-darwin](https://github.com/nix-darwin/nix-darwin)
rather than NixOS, and the two don't share system options, so the system
modules are split by OS: `modules/nixos` for the Linux hosts and
`modules/darwin` for the Mac. home-manager is the same on both, which is why
`home/modules` is shared. Anything that only makes sense on a Mac lives in
`home/modules/darwin`, which only the `macbook` host imports.

GUI apps on the Mac come from Homebrew, declared in
`modules/darwin/homebrew.nix`, because they need a stable path in
`/Applications` to keep their Accessibility grants. The desktop mirrors the
Linux one with the same modifier (Alt) and bindings:

| NixOS | macOS |
|---|---|
| Hyprland | AeroSpace |
| eww | SketchyBar |
| hyprland borders | JankyBorders |
| kitty | Ghostty |
| rofi | Raycast |

## Layout

```
flake.nix              # mkHost / mkDarwin helpers + the host outputs
hosts/<host>/          # configuration.nix, home.nix, users.nix, variables.nix
modules/nixos/         # NixOS system modules (default.nix aggregates them)
modules/darwin/        # nix-darwin system modules (nix, homebrew, defaults)
home/modules/          # home-manager modules shared by every host
home/modules/desktop/  # Linux GUI home modules (hyprland, kitty, waybar, rofi)
home/modules/darwin/   # macOS-only home modules (desktop configs, tmux, shell extras)
```

## Fresh install

On a freshly installed NixOS machine (with a normal user account created during
the NixOS install):

```sh
nix-shell -p git                      # if git isn't available yet
git clone <this-repo> ~/cafeos
cd ~/cafeos
./install-cafeos.sh                    # defaults to the "laptop" host
```

`install-cafeos.sh` verifies it's on NixOS, sets the `username` in `flake.nix`
and `keyboardLayout` in the host's `variables.nix`, generates this machine's
`hosts/<host>/hardware.nix`, stages it so the flake can see it, and runs the
first `nixos-rebuild switch --flake .#<host>`. Pass a host name to install a
different one, e.g. `./install-cafeos.sh desktop`.

### macOS

Install Nix with the [Lix installer](https://lix.systems/install/), clone this
repo to `~/cafeos` and the dotfiles repo (for the nvim config) to `~/dotfiles`,
then run the first switch:

```sh
sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake "$HOME/cafeos#macbook"
```

Homebrew, the Xcode command line tools, 1Password, Karabiner-Elements and
Raycast are assumed to be installed already. home-manager won't replace existing symlinks
such as `~/.zshrc`, so remove those first. macOS asks for Accessibility access
for AeroSpace on first launch, and SketchyBar needs it too for the Wi-Fi and
battery popovers.

## Build / switch

Once installed, rebuild with the matching host:

```sh
sudo nixos-rebuild switch --flake .#desktop   # bare-metal desktop
sudo nixos-rebuild switch --flake .#laptop    # bare-metal laptop
sudo nixos-rebuild switch --flake .#wsl        # NixOS-WSL
sudo darwin-rebuild switch --flake .#macbook   # Mac
```

The `rb` command does this for the current host: it builds the system as the
normal user, prints the package diff against the running system, and only then
asks for sudo to switch. It stops early if the repo has untracked files, since
flakes don't see those.

## Notes

- `hosts/default` is a bare template (no `hardware.nix`) and is not wired into
  `flake.nix`; the real hosts (`desktop`, `laptop`, `wsl`) each carry their own
  generated `hardware.nix`.
- The `laptop` host defaults to `drivers.nvidia.enable = false`; flip it to
  `true` in `hosts/laptop/configuration.nix` if the machine has an Nvidia GPU.
