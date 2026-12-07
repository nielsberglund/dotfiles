#!/usr/bin/env bash
# Library: defines install_brew_packages. Source after utils.sh.

# App Store apps from the Brewfile's `mas` lines. mas 7 needs root and calls
# /usr/bin/sudo itself, which can't prompt without a terminal (it ignores
# SUDO_ASKPASS without -A). Running mas under our own `sudo` instead lets
# step.sh's `sudo -A` wrapper show the password dialog. brew bundle then finds
# these apps installed and skips them.
install_mas_apps() {
  local ids
  ids=$(sed -nE 's/^mas "[^"]*", *id: *([0-9]+).*/\1/p' "$DOTFILES_DIR/Brewfile")
  [ -z "$ids" ] && return 0
  command -v mas &> /dev/null || brew install mas || return 1
  # shellcheck disable=SC2086 # one argument per id
  sudo mas install $ids
}

install_brew_packages() {
  install_mas_apps || warn "Some App Store apps failed to install; brew bundle will retry them."
  brew bundle --file="$DOTFILES_DIR/Brewfile"
}
