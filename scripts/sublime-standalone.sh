#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/utils.sh"

info "Sublime Text settings"
link "$DOTFILES_DIR/sublime/sublimetext/Packages/User" "$HOME/Library/Application Support/Sublime Text/Packages/User"
success "Finished Sublime Text settings"
