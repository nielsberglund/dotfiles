#!/usr/bin/env bash


SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/scripts" && pwd)"

. "$SCRIPT_DIR/utils.sh"
. "$SCRIPT_DIR/brew.sh"
. "$SCRIPT_DIR/osx.sh"
. "$SCRIPT_DIR/fonts.sh"
. "$SCRIPT_DIR/symlinks.sh"
. "$SCRIPT_DIR/vscode.sh"
. "$SCRIPT_DIR/clonerepos.sh"
. "$SCRIPT_DIR/oh-my-zsh.sh"

cleanup() {
  info "Finishing..."
}

wait_input() {
  read -p "Press enter to continue: "
}


ensure_sudo

main() {
  info "Installing ..."


  info "Installing Homebrew Packages"
  info "################################################"
  wait_input
  install_brew_packages
  success "Finished installing Homebrew packages"

  info "Installing Fonts"
  info "################################################"
  wait_input
  install_fonts
  success "Finished installing fonts"

  #info "Installing Oh-my-zsh"
  #info "################################################"
  #wait_input
  #install_oh_my_zsh
  #success "Finished installing Oh-my-zsh"

  info "Mac Configuration"
  info "################################################################################"
  wait_input
  setup_osx
  success "Finished configuring MacOS defaults. NOTE: A restart is needed"
  
  info "Symlinks"
  info "################################################################################"
  wait_input
  create_symlinks
  success "Finished creating symlinks"

  info "VSCode Extensions"
  info "################################################################################"
  wait_input
  install_vscode_extensions
  success "Finished installing VSCode extensions"

  info "Clone Git Repos"
  info "################################################################################"
  wait_input
  clone_repos
  success "Finished cloning repos."

  
  success "Done"

  info "System needs to restart. Restart?"

  select yn in "y" "n"; do
    case $yn in
        y ) sudo shutdown -r now; break;;
        n ) exit;;
    esac
  done
}

main
