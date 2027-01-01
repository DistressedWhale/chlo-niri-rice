# Runs after Home Manager initializes shell tools.

# Prevent bare fd from listing the full tree.
fd() {
  if [[ $# -eq 0 ]]; then
    command fd --help
  else
    command fd "$@"
  fi
}

fastfetch
