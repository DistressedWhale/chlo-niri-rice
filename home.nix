{ config, pkgs, lib, user, ... }:
{
  home.username = user.username;
  home.homeDirectory = user.homeDirectory;

  # Home Manager compatibility baseline. Do not change after installation.
  home.stateVersion = "26.05";

  programs.home-manager.enable = true;
  manual.manpages.enable = false;

  # Provide NixOS-style session variables on Fedora.
  targets.genericLinux.enable = true;
  fonts.fontconfig.enable = true;

  # Make Nix tools available to GUI and systemd user services after login.
  systemd.user.sessionVariables = {
    PATH = "${config.home.homeDirectory}/.nix-profile/bin:/nix/var/nix/profiles/default/bin:\${PATH}";
  };

  # --- Shell ---
  # Keep generated store paths here and portable shell code in dotfiles/.
  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    oh-my-zsh = {
      enable = true;
      plugins = [ "git" ];
      # Empty theme because Starship draws the prompt.
      theme = "";
    };

    plugins = [
      {
        name = "fzf-tab";
        src = "${pkgs.zsh-fzf-tab}/share/fzf-tab";
      }
    ];

    shellAliases = {
      reload = "exec zsh";
    };

    initContent = lib.mkMerge [
      # Before Home Manager's generated shell setup.
      (lib.mkOrder 500 (builtins.readFile ./dotfiles/zshrc-early.zsh))
      # After Home Manager initializes starship, fzf, and zoxide.
      (lib.mkOrder 1500 (builtins.readFile ./dotfiles/zshrc.zsh))
    ];
  };

  programs.starship.enable = true;
  programs.fzf.enable = true;
  programs.zoxide.enable = true;
  programs.fastfetch.enable = true;

  xdg.configFile."fastfetch/config.jsonc".source =
    ./dotfiles/fastfetch/config.jsonc;

  # --- Live-edited config ---
  # These writable links remain outside Home Manager generations.
  home.file.".config/starship.toml".source =
    config.lib.file.mkOutOfStoreSymlink
      "${user.repoDir}/dotfiles/starship.toml";

  home.file.".config/kitty".source =
    config.lib.file.mkOutOfStoreSymlink
      "${user.repoDir}/dotfiles/kitty";

  home.file.".config/niri/config.kdl".source =
    config.lib.file.mkOutOfStoreSymlink
      "${user.repoDir}/dotfiles/niri/config.kdl";

  # Noctalia updates this file from its settings UI.
  home.file.".local/state/noctalia/settings.toml".source =
    config.lib.file.mkOutOfStoreSymlink
      "${user.repoDir}/dotfiles/noctalia/settings.toml";

  # Let the CLI find this flake without --flake.
  home.file.".config/home-manager".source =
    config.lib.file.mkOutOfStoreSymlink
      "${user.repoDir}";

  # Optional: install Steam's GE-Proton compatibility tool and update it via Nix.
  # Start Steam once before you enable this, so that Steam creates ~/.steam/root.
  # home.file.".steam/root/compatibilitytools.d/GE-Proton".source =
  #   "${pkgs.proton-ge-bin.steamcompattool}/";

  # Plasma hides this bridge. Exclude it from Niri to avoid a visible window.
  home.file.".config/autostart/org.kde.xwaylandvideobridge.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Xwayland Video Bridge
    Exec=xwaylandvideobridge
    Icon=org.kde.xwaylandvideobridge
    NoDisplay=true
    StartupNotify=false
    X-KDE-autostart-phase=2
    NotShowIn=niri;
  '';

  # Use GTK file dialogs because the GNOME portal requires Nautilus.
  xdg.configFile."xdg-desktop-portal/niri-portals.conf".text = ''
    [preferred]
    default=gnome;gtk;
    org.freedesktop.impl.portal.FileChooser=gtk;
    org.freedesktop.impl.portal.Access=gtk;
    org.freedesktop.impl.portal.Notification=gtk;
    org.freedesktop.impl.portal.Secret=gnome-keyring;
  '';

  # --- niri session services ---
  # Bind Noctalia to Niri instead of Plasma's graphical session.
  systemd.user.services.noctalia = {
    Unit = {
      Description = "Noctalia desktop shell";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
      Requisite = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "/usr/bin/noctalia";
      Restart = "on-failure";
      Slice = "session.slice";
    };
    Install.WantedBy = [ "niri.service" ];
  };

  # --- Garbage collection ---
  # Retain one month of offline rollbacks.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  home.sessionVariables = {
    PAGER = "moor";
    KITTY_CONF = "${config.home.homeDirectory}/.config/kitty/kitty.conf";
    # Single quotes survive Home Manager's double-quoted shell output.
    # Home Manager emits CTRL_T first, so do not reference DEFAULT here.
    FZF_DEFAULT_COMMAND = "rg --files --hidden --glob '!.git'";
    FZF_CTRL_T_COMMAND = "rg --files --hidden --glob '!.git'";
  };

  # --- Helper scripts & CLI packages ---
  home.packages = [
    (pkgs.writeShellApplication {
      name = "hm-apply";
      runtimeInputs = with pkgs; [ coreutils ];
      text = builtins.readFile ./scripts/hm-apply.sh;
    })
  ] ++ (with pkgs; [
    nerd-fonts.inconsolata-lgc
    fd
    bat
    gh
    ripgrep
    yt-dlp
    moor
    jq
    _7zz
  ]);
}
