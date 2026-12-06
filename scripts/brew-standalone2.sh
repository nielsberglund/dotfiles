#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/utils.sh"
. "$SCRIPT_DIR/brew.sh"

ensure_sudo
install_brew_packages
success "Finished installing Homebrew packages"
