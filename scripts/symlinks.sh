#!/usr/bin/env bash
# Library: what the repo manages, and create_symlinks to put it in place.
# Source after utils.sh. backup.sh uses the same lists to copy things back.

# Files and folders that are symlinked: "<path in repo>|<live path>"
dotfile_links() {
  local as="$HOME/Library/Application Support"
  cat <<EOF
vscode/settings.json|$as/Code/User/settings.json
git/.gitconfig|$HOME/.gitconfig
git/.gitignore_global|$HOME/.gitignore_global
zsh/.zshrc|$HOME/.zshrc
zsh/.p10k.zsh|$HOME/.p10k.zsh
sublime/sublimetext/Packages/User|$as/Sublime Text/Packages/User
pandocsrc/pandoc|$HOME/.local/share/pandoc
rex/init.lua|$HOME/.config/rex/init.lua
EOF
}

# App preferences: "<path in repo>|<defaults domain>"
# These are imported/exported with `defaults` rather than symlinked: macOS's
# preferences daemon replaces a symlinked .plist with a real file, after which
# changes silently stop reaching the repo.
dotfile_plists() {
  cat <<EOF
iterm2/com.googlecode.iterm2.plist|com.googlecode.iterm2
office/com.microsoft.office.plist|com.microsoft.office
office/com.microsoft.shared.plist|com.microsoft.shared
EOF
}

create_symlinks() {
  local rel live domain

  while IFS='|' read -r rel live; do
    info "Linking $live"
    link "$DOTFILES_DIR/$rel" "$live"
  done < <(dotfile_links)
  success "Finished symlinks"

  while IFS='|' read -r rel domain; do
    if [ -f "$DOTFILES_DIR/$rel" ]; then
      info "Importing preferences for $domain"
      # A leftover symlink would make `defaults` write into the repo file.
      [ -L "$HOME/Library/Preferences/$domain.plist" ] && rm -f "$HOME/Library/Preferences/$domain.plist"
      defaults import "$domain" "$DOTFILES_DIR/$rel"
    fi
  done < <(dotfile_plists)
  success "Finished app preferences"

  link_vscode_profiles
  install_quick_actions
}

# Print "<name>|<folder>" for every VS Code profile (from storage.json).
vscode_profiles() {
  local user_dir="$HOME/Library/Application Support/Code/User"
  local storage="$user_dir/globalStorage/storage.json"
  [ -f "$storage" ] || return 0
  /usr/bin/python3 - "$storage" "$user_dir" <<'PY'
import json, os, sys
data = json.load(open(sys.argv[1]))
for p in data.get("userDataProfiles", []):
    loc = p.get("location", "")
    if loc.startswith("file://"):
        loc = loc[len("file://"):]
    elif not loc.startswith("/"):
        loc = os.path.join(sys.argv[2], "profiles", loc)
    print(f'{p.get("name", "")}|{loc}')
PY
}

# Link vscode/profiles/<name>/settings.json into the VS Code profile called
# <name>. VS Code gives each profile a random folder id, so look it up by name.
# The profile must already exist (create it in VS Code first).
link_vscode_profiles() {
  local dir name pname pdir target

  for dir in "$DOTFILES_DIR"/vscode/profiles/*/; do
    [ -f "$dir/settings.json" ] || continue
    name=$(basename "$dir")
    info "VSCode profile '$name'"

    target=""
    while IFS='|' read -r pname pdir; do
      [ "$pname" = "$name" ] && target="$pdir"
    done < <(vscode_profiles)

    if [ -z "$target" ]; then
      warn "No VSCode profile named '$name'. Create it in VSCode, then rerun. Skipping..."
      continue
    fi

    link "${dir%/}/settings.json" "$target/settings.json"
    success "Finished VSCode profile '$name'"
  done
}

# Copy the Finder Quick Actions in mac-workflows/ into ~/Library/Services.
install_quick_actions() {
  local wf
  mkdir -p "$HOME/Library/Services"
  for wf in "$DOTFILES_DIR"/mac-workflows/*.workflow; do
    [ -d "$wf" ] || continue
    rm -rf "$HOME/Library/Services/$(basename "$wf")"
    cp -R "$wf" "$HOME/Library/Services/"
  done
  success "Finished Quick Actions"
}
