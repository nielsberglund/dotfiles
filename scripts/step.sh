#!/usr/bin/env bash
# Run one setup step on its own, with no "press enter" pauses and no restart
# prompt. Used by the dotfiles-setup skill; setup.sh is the interactive version.
#
#   scripts/step.sh <step>
#
# Steps, in setup order: brew fonts osx symlinks vscode repos
#
# Without a terminal, sudo asks for the password in a macOS dialog
# (scripts/askpass.sh), so steps that need sudo work when run by Claude Code.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

. "$SCRIPT_DIR/utils.sh"
. "$SCRIPT_DIR/brew.sh"
. "$SCRIPT_DIR/osx.sh"
. "$SCRIPT_DIR/fonts.sh"
. "$SCRIPT_DIR/symlinks.sh"
. "$SCRIPT_DIR/vscode.sh"
. "$SCRIPT_DIR/clonerepos.sh"

STEPS="brew fonts osx symlinks vscode repos"

if [ ! -t 0 ] && [ -z "$SUDO_ASKPASS" ]; then
  export SUDO_ASKPASS="$SCRIPT_DIR/askpass.sh"
fi
# sudo only uses SUDO_ASKPASS when given -A (tested on macOS: without a terminal
# it fails instead), so the scripts' own sudo calls get -A here. Homebrew adds
# -A itself whenever SUDO_ASKPASS is set.
if [ -n "$SUDO_ASKPASS" ]; then
  sudo() { command sudo -A "$@"; }
fi

# Homebrew may not be on PATH yet in a fresh shell.
if ! command -v brew &> /dev/null && [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

case "$1" in
  brew)     ensure_sudo; install_brew_packages ;;
  fonts)    install_fonts ;;
  osx)      ensure_sudo; setup_osx ;;
  symlinks) create_symlinks ;;
  vscode)   install_vscode_extensions ;;
  repos)    clone_repos ;;
  *)
    err "Usage: $(basename "$0") <step>   steps: $STEPS"
    exit 2
    ;;
esac
