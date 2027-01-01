# Runs before Home Manager's own block. Keep this file small.
# Preserve the first PATH entry when reload re-sources this file.
typeset -U path PATH

# Prefer personal scripts, then Nix, then language package managers.
path=(
  $HOME/.local/bin
  $HOME/.nix-profile/bin
  /nix/var/nix/profiles/default/bin
  $HOME/.cargo/bin
  $HOME/go/bin
  $path
)
export PATH

# Set fpath before oh-my-zsh runs compinit.
fpath=(~/.nix-profile/share/zsh/site-functions $fpath)

# Override oh-my-zsh's terminal title.
ZSH_THEME_TERM_TITLE_IDLE="%(4~|…/%3~|%~)"
