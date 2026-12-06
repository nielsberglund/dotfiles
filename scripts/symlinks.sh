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

  link_vscode_profiles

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

# Link vscode/profiles/<name>/settings.json into the VS Code profile called
# <name>. VS Code gives each profile a random folder id, so look it up by name
# in storage.json. The profile must already exist (create it in VS Code first).
link_vscode_profiles() {
  local user_dir="$HOME/Library/Application Support/Code/User"
  local storage="$user_dir/globalStorage/storage.json"
  local dir name location target

  for dir in "$DOTFILES_DIR"/vscode/profiles/*/; do
    [ -f "$dir/settings.json" ] || continue
    name=$(basename "$dir")
    info "VSCode profile '$name'"

    location=""
    if [ -f "$storage" ]; then
      location=$(/usr/bin/python3 - "$storage" "$name" <<'PY'
import json, sys
data = json.load(open(sys.argv[1]))
for p in data.get("userDataProfiles", []):
    if p.get("name") == sys.argv[2]:
        print(p.get("location", ""))
        break
PY
)
    fi

    if [ -z "$location" ]; then
      warn "No VSCode profile named '$name'. Create it in VSCode, then rerun. Skipping..."
      continue
    fi

    case "$location" in
      file://*) target="${location#file://}" ;;
      /*)       target="$location" ;;
      *)        target="$user_dir/profiles/$location" ;;
    esac

    link "${dir%/}/settings.json" "$target/settings.json"
    success "Finished VSCode profile '$name'"
  done
}
