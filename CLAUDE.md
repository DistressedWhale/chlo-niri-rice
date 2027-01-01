# Claude Setup Guide: Fedora 44 KDE + Niri + Noctalia + Nix Home Manager

This repository is a clean starter kit for setting up a **Fedora 44 KDE** desktop with **Niri** (scrollable tiling Wayland compositor), **Noctalia** (desktop bar/launcher/shell), **Kitty**, **Zsh + Starship**, and **Nix Home Manager** for declarative CLI tools and dotfiles.

When the user asks you to help set up this machine (right after booting a fresh Fedora 44 KDE install), follow this playbook.

## Architecture at a glance

- **Fedora 44 (`dnf`)** provides the OS, Plasma fallback session, login manager, and desktop binaries (`niri`, `noctalia`, `kitty`, `xwayland-satellite`, `xdg-desktop-portal-gtk`, `xdg-desktop-portal-gnome`, `wl-clipboard`, `cliphist`, `swaylock`, `playerctl`, `brightnessctl`, `ddcutil`, `gnome-keyring`, `zsh`).
- **Nix + Home Manager (`~/nix-config`)** manages CLI tools (`ripgrep`, `fd`, `bat`, `moor`, `jq`, `gh`, `yt-dlp`, `7zz`, `fzf`, `zoxide`, `starship`, `fastfetch`, `nerd-fonts.inconsolata-lgc`), `oh-my-zsh` + `fzf-tab`, the `noctalia` systemd user service, `niri-portals.conf`, and live writable symlinks into `dotfiles/`.
- **`dnf` remains an easy fallback** for any GUI app, driver, or system package that is simpler outside Nix.
- **Independent Git repo:** the user owns this repo themselves (`startup.sh` runs `git init`). Never point remotes at anyone else's dotfiles repo. If `~/nix-config` was cloned directly, its `origin` still points at the starter repo: remove that remote before the first `hm-apply`.

## Step-by-step setup flow

### Phase 1: Inspect the fresh machine first
Check these before running changes:
1. OS & session: `cat /etc/os-release`, `echo "$XDG_CURRENT_DESKTOP $XDG_SESSION_TYPE"`
2. GPU vendor: `lspci | grep -iE 'vga|3d|display'`
3. Existing tools: `command -v dnf nix git zsh niri noctalia`
4. Where this repo currently lives (`pwd`) vs target `~/nix-config`.

### Phase 2: Run `startup.sh`
`./startup.sh` automates the full first-boot install:
1. Copies this folder to `~/nix-config` (if run from e.g. `~/Downloads/niri-starter`).
2. Installs the Fedora 44 desktop packages via `sudo dnf install`.
3. Installs Nix (Determinate Systems installer, SELinux-friendly, flakes enabled).
4. Generates `user.nix` with the user's username, home directory, and repo path.
5. Replaces `__HOME__` (and optional weather city) in `dotfiles/noctalia/settings.toml`.
6. Creates `~/Pictures/Wallpapers`, `~/.local/share/noctalia-plugins`, and copies `dotfiles/niri/noctalia.kdl.default` to `~/.config/niri/noctalia.kdl` if missing.
7. Initializes a fresh local git repo (`git init -b main`, `git add -A`) so Nix flakes see all files.
8. Runs the first `nix run home-manager -- switch -b pre-hm-backup --flake ~/nix-config#"$USER"`.
9. Switches the login shell to `zsh` (`chsh -s /usr/bin/zsh`).

**Important terminal note:** `sudo dnf`, the Nix installer, and `chsh` ask for the user's password. If your shell environment cannot prompt for `sudo` interactively, give the user the exact command (`./startup.sh`) to run in their own terminal, or run the non-sudo steps after they finish `sudo dnf install` and Nix installation.

### Phase 3: First login into Niri
Have the user log out of KDE Plasma, select **Niri** in the session menu on the login screen, and log back in. Then help with:
1. **Monitor layout:** Run `niri msg outputs` to get exact monitor names, supported modes, and refresh rates. Add `output "..."` blocks to `dotfiles/niri/config.kdl` (live-symlinked, so Niri reloads automatically on save!).
2. **Wallpapers:** Drop images into `~/Pictures/Wallpapers` or pick a folder in Noctalia's wallpaper panel.
3. **Personal Git repo:** Help the user set `git config --global user.name` and `user.email`, make the initial commit if `startup.sh` skipped it, and attach their own GitHub/GitLab/Gitea remote. Recommend a private repo, because the config holds their username and weather location (`git remote add origin ... && git push -u origin main`).

### Phase 4: Optional extras to ask the user about

`startup.sh` does not set these up. When the desktop works, go through this list **with the user**. Ask about a few items at a time, explain each one in a sentence, and skip what does not fit the machine. Do not enable anything without a yes.

**Extras to install**

| Ask | If yes |
|---|---|
| Do you play games on Steam? | Set up GE-Proton, see below. |
| Is there an Nvidia GPU? (check `lspci` first) | Set up the driver and hide the X11 tool, see below. |
| Which browser, chat and media apps do you want? | Install them with `dnf` or Flatpak. |
| Which other CLI tools do you want? | Add them to `home.packages` in `home.nix`. |
| Do you want Noctalia plugins? | Enable them in Noctalia's settings. The official and community sources are already listed. |

**Knobs to tweak**

| Ask | Where |
|---|---|
| Which keyboard layout? | `input.keyboard.xkb` in `config.kdl`, for example `layout "gb"`. If it is empty, Niri uses the system layout (`localectl status`). |
| Mouse acceleration on or off? It is off now. | `input.mouse`: remove `accel-profile "flat"` to turn it on. |
| Touchpad: natural scrolling and tap to click? Both are on. | `input.touchpad` |
| Paste with a middle click? It is off now. | Remove the `clipboard { disable-primary }` block. |
| Num Lock on at login? It is on now. | `input.keyboard.numlock` |
| Which screenshot keys? Now `Print` and `Mod+Shift+S`. | `binds` |
| Window gaps, default width, rounded corners, animations? | `layout`, `window-rule` and `animations` |
| Theme, light or dark mode, bar widgets? | Noctalia's settings |
| Weather location? | `[location] address` in `dotfiles/noctalia/settings.toml`, or Noctalia's settings |
| Wallpaper rotation? It changes every 4 hours. | `[wallpaper.automation]` |
| Screen time tracking? It is on now. | `screen_time_enabled` in `[shell]` |
| Terminal font, size and transparency? | `dotfiles/kitty/kitty.conf` |
| System info in each new terminal? It is on now. | Remove `fastfetch` from the end of `dotfiles/zshrc.zsh`. |

All `config.kdl` names refer to `dotfiles/niri/config.kdl`. Run `niri validate` after each edit.

**Steam GE-Proton**

GE-Proton is a community build of Proton that fixes some Windows games.

1. Install Steam. On Fedora it comes from RPM Fusion nonfree. The link below is for that RPM, not for the Flatpak.
2. Start Steam once and let it finish its update. Check that `~/.steam/root` is a symlink. Do not enable the block before that, because Home Manager would create `~/.steam/root` as a real directory.
3. Uncomment the `GE-Proton` block in `home.nix`.
4. Run `hm-apply "Add GE-Proton"`, then restart Steam.
5. Pick GE-Proton in Steam's compatibility settings, for all games or for one game.

`nix flake update` and `hm-apply` update it later.

**Nvidia**

Ask before you install the driver. It comes from RPM Fusion, and with Secure Boot on, the user must also enrol a signing key. Fedora's X11 `nvidia-settings` autostart can show a warning on Wayland. This block in `home.nix` hides it:

```nix
home.file.".config/autostart/nvidia-settings-user.desktop".text = ''
  [Desktop Entry]
  Type=Application
  Name=nvidia-settings
  Hidden=true
'';
```

## Day-to-day maintenance

- **Live-edited configs** (`dotfiles/niri/config.kdl`, `dotfiles/noctalia/settings.toml`, `dotfiles/kitty/*`, `dotfiles/starship.toml`): linked via `mkOutOfStoreSymlink`, so edits take effect right away without running `home-manager switch`.
- **Applying `home.nix` changes** (new CLI packages, shell aliases, env vars):
  - `hm-apply "short description"` runs `home-manager switch`, commits everything in `~/nix-config`, and pushes if a Git upstream is set.
  - Or run `home-manager switch` directly to test before committing.
- **Updating Nix packages:** run `nix flake update` inside `~/nix-config`, then `hm-apply "Update flake inputs"`.
- **Installing packages:** prefer adding CLI tools to `home.packages` in `home.nix`; use `sudo dnf install` (or Flatpak) whenever a GUI app or system tool is easier via Fedora.

## Common troubleshooting

- **`nix` command not found right after install:** Open a new terminal or `source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh`.
- **Flake complains a file does not exist:** Inside a git repo, Nix only sees tracked files. Run `git -C ~/nix-config add -A` before `home-manager switch`.
- **Niri complains `noctalia.kdl` is missing:** Copy `~/nix-config/dotfiles/niri/noctalia.kdl.default` to `~/.config/niri/noctalia.kdl`. Keep it as a normal writable file (not a read-only Nix store link) so Noctalia can rewrite its theme colors.
- **Noctalia did not start in Niri:** Check `systemctl --user status noctalia.service` and make sure `/usr/bin/noctalia` is installed (`rpm -q noctalia`).
- **Existing files blocked `home-manager switch`:** Pass `-b pre-hm-backup` (`home-manager switch -b pre-hm-backup`) to back up colliding files cleanly.
