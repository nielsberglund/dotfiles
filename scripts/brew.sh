#!/usr/bin/env bash
# Library: defines install_brew_packages. Source after utils.sh.

install_brew_packages() {
  brew bundle --file="$DOTFILES_DIR/Brewfile"
}
