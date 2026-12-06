#!/usr/bin/env bash
# Shared helpers. Source this file; it does not do anything on its own.

# Root of the dotfiles checkout, wherever it is and whoever runs it.
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export DOTFILES_DIR

reset_color=$(tput sgr 0)

info() {
  printf "%s[*] %s%s\n" "$(tput setaf 4)" "$1" "$reset_color"
}

success() {
  printf "%s[*] %s%s\n" "$(tput setaf 2)" "$1" "$reset_color"
}

err() {
  printf "%s[*] %s%s\n" "$(tput setaf 1)" "$1" "$reset_color"
}

# Alias: several scripts call `error`.
error() {
  err "$@"
}

warn() {
  printf "%s[*] %s%s\n" "$(tput setaf 3)" "$1" "$reset_color"
}

# Ask for the sudo password once and keep the timestamp fresh until the
# calling script exits.
ensure_sudo() {
  info "Prompting for sudo pwd"
  if sudo -v; then
    while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &
    success "Sudo credentials updated."
  else
    error "Could not get sudo credentials."
  fi
}

# Replace $2 with a symlink pointing at $1, creating parent folders as needed.
link() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  rm -rf "$dest"
  ln -s "$src" "$dest"
  chflags -h nouchg "$dest" 2>/dev/null || true
}
