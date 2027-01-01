# Fedora 44 + Niri + Noctalia + Nix Home Manager Starter

My personal setup for **Fedora 44 KDE** with:

- **Niri** scrollable tiling Wayland compositor 
- **Noctalia** bar, launcher, notifications, lockscreen, and Catppuccin theming (from Fedora 44 repos)
- **Kitty** terminal with Catppuccin Macchiato theme, custom rounded Powerline tabs, and Inconsolata LGC Nerd Font
- **Zsh** with Oh My Zsh, `fzf-tab`, autosuggestions, syntax highlighting, **Starship** prompt, and **Fastfetch**
- **Nix + Home Manager** for CLI tools, shell setup, and live-symlinked dotfiles

The intention is for this repo to be used on a fresh install of Fedora 44 KDE

## Quick start (on a fresh Fedora 44 KDE install)

1. Copy or clone this folder onto the new PC, for example to `~/Downloads/niri-starter`. Do not clone it straight to `~/nix-config`: `startup.sh` creates your own copy there, with its own Git history.
   ```sh
   git clone https://github.com/DistressedWhale/chlo-niri-rice.git ~/Downloads/niri-starter
   ```

2. Open a terminal inside it and run:

   ```sh
   ./startup.sh
   ```

   `CLAUDE.md` also contains help for an agent to walk you through the setup, with the full checklist

3. Log out of KDE Plasma, pick **Niri** in the session menu on the login screen, and sign in.

## Niri shortcuts

| Shortcut | Action |
|---|---|
| `Mod+T` | Open Kitty terminal |
| `Mod+D` | Open Noctalia launcher |
| `Super+L` | Lock screen |
| `Mod+Q` | Close window |
| `Print` or `Mod+Shift+S` | Take a screenshot |
| `Mod+Shift+/` | Show full hotkey overlay |
| `Ctrl+Shift+Mod+Left/Right` | Move window onto next/previous monitor
| `Ctrl+Shift+Mod+Up/Down` | Move window onto next/previous workspace

## Making it yours

`CLAUDE.md` has a list of optional extras, such as Steam GE-Proton, Nvidia fixes and keyboard layout. Your agent can go through it with you.

- **Monitors:** Inside Niri, run `niri msg outputs` and add your display layout to `~/nix-config/dotfiles/niri/config.kdl`.
- **Wallpapers & weather:** Put wallpapers in `~/Pictures/Wallpapers` and configure weather/theme in Noctalia's settings UI (saved straight into `~/nix-config/dotfiles/noctalia/settings.toml`).
- **Adding CLI tools:** Add packages to `home.packages` in `~/nix-config/home.nix`, then apply and commit with:

  ```sh
  hm-apply "Add ripgrep / tools"
  ```

- **Git remote:** `startup.sh` initializes a brand-new local Git repo in `~/nix-config`. Connect your own repo whenever you like:

  ```sh
  git -C ~/nix-config remote add origin <your-repo-url>
  git -C ~/nix-config push -u origin main
  ```

  Prefer a private repo, your config will contain your username and weather location.

## Licence

GPL-3.0. See `LICENSE`. `dotfiles/niri/config.kdl` is based on niri's default config. The Kitty theme is Catppuccin Macchiato (MIT).
