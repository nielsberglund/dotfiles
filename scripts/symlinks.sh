#!/usr/bin/env bash
# Library: defines create_symlinks. Source after utils.sh.

create_symlinks() {
  local appsupport="$HOME/Library/Application Support"

  info "iTerm plist"
  link "$DOTFILES_DIR/iterm2/com.googlecode.iterm2.plist" "$HOME/Library/Preferences/com.googlecode.iterm2.plist"
  success "Finished iTerm plist"

  info "Office Settings"
  link "$DOTFILES_DIR/office/com.microsoft.shared.plist" "$HOME/Library/Preferences/com.microsoft.shared.plist"
  link "$DOTFILES_DIR/office/com.microsoft.office.plist" "$HOME/Library/Preferences/com.microsoft.office.plist"
  success "Finished Office Settings"

  # Azure Data Studio is retired; settings kept in ads/ for reference.
  # info "Azure Data Studio settings"
  # link "$DOTFILES_DIR/ads/keybindings.json" "$appsupport/azuredatastudio/User/keybindings.json"
  # link "$DOTFILES_DIR/ads/settings.json" "$appsupport/azuredatastudio/User/settings.json"
  # success "Finished Azure Data Studio settings"

  info "VSCode settings"
  link "$DOTFILES_DIR/vscode/settings.json" "$appsupport/Code/User/settings.json"
  success "Finished VSCode settings"

  info "Git config"
  link "$DOTFILES_DIR/git/.gitconfig" "$HOME/.gitconfig"
  link "$DOTFILES_DIR/git/.gitignore_global" "$HOME/.gitignore_global"
  success "Finished Git config"

  info "zshrc"
  link "$DOTFILES_DIR/zsh/.zshrc" "$HOME/.zshrc"
  success "Finished zshrc"

  info "p10k"
  link "$DOTFILES_DIR/zsh/.p10k.zsh" "$HOME/.p10k.zsh"
  success "Finished p10k"

  info "Sublime Text"
  link "$DOTFILES_DIR/sublime/sublimetext/Packages/User" "$appsupport/Sublime Text/Packages/User"
  success "Finished Sublime Text"

  info "Pandoc"
  link "$DOTFILES_DIR/pandocsrc/pandoc" "$HOME/.local/share/pandoc"
  success "Finished Pandoc"
}
