#!/usr/bin/env bash
# Library: defines install_fonts. Source after utils.sh.

install_fonts() {
  mkdir -p "$HOME/Library/Fonts"
  cp "$DOTFILES_DIR"/Fonts/*.ttf "$HOME/Library/Fonts/"
  success "Fonts installed."
}
