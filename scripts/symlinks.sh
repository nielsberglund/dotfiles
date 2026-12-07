#!/usr/bin/env bash
# Library: what the repo manages, and create_symlinks to put it in place.
# Source after utils.sh. backup.sh uses the same lists to copy things back.

# Files and folders that are symlinked: "<path in repo>|<live path>"
dotfile_links() {
  local as="$HOME/Library/Application Support"
  # Claude Code keeps memory per starting folder, named after its path.
  local claude_rex="$HOME/.claude/projects/$(echo "$HOME/.config/rex" | tr '/.' '--')"
  cat <<EOF
vscode/settings.json|$as/Code/User/settings.json
git/.gitconfig|$HOME/.gitconfig
git/.gitignore_global|$HOME/.gitignore_global
zsh/.zshrc|$HOME/.zshrc
zsh/.p10k.zsh|$HOME/.p10k.zsh
sublime/sublimetext/Packages/User|$as/Sublime Text/Packages/User
pandocsrc/pandoc|$HOME/.local/share/pandoc
rex/init.lua|$HOME/.config/rex/init.lua
claude/memory|$claude_rex/memory
EOF
}

# App preferences: "<path in repo>|<defaults domain>"
# These are imported/exported with `defaults` rather than symlinked: macOS's
# preferences daemon replaces a symlinked .plist with a real file, after which
# changes silently stop reaching the repo.
dotfile_plists() {
  cat <<EOF
office/com.microsoft.office.plist|com.microsoft.office
office/com.microsoft.shared.plist|com.microsoft.shared
EOF
}

# Selected keys of an app's preferences:
#   "<path in repo>|<defaults domain>|<comma-separated keys>[|sandboxed]"
# For apps whose domain is mostly per-machine state (window positions, history,
# folder-access grants), only the listed keys are saved and restored; the rest
# is left alone. Mark App Store (sandboxed) apps "sandboxed": their preferences
# live in ~/Library/Containers/<domain>, which only exists once the app has been
# opened, so restoring is skipped with a warning until then.
dotfile_pref_keys() {
  cat <<EOF
rex/com.superlogical.rex.plist|com.superlogical.rex|Workspace.sidebarPosition,Workspace.sidebarCollapsed,Workspace.tabStyle,Workspace.tabBarEdge,Workspace.lightThemeID,Workspace.darkThemeID
folders/com.minttype.folders.plist|com.minttype.folders|containersInICloud,dateStyle,fontSize,openWithApps,pathBarPosition,relativeDate,reorderFavorites,showExtension,showHiddenDirs,showHiddenFiles,showSidebar,showTags,sortOrder,sortOrderArchive,sorting,sortingArchive,tableSettings,terminalAppPath,treeOrderByType2,NSToolbar Configuration MainToolbar|sandboxed
EOF
}

# Copy the listed keys of a domain into a repo plist (save), or merge the repo
# plist's keys into the domain (restore).
# Usage: pref_keys save|restore <file> <domain> <comma-separated keys>
#
# Restore writes one key at a time with `defaults write`, passing each value as
# a property-list fragment so dicts, arrays and data survive. `defaults import`
# can't be used: for a sandboxed app's domain it exits 0 but writes nothing
# (tested on macOS 27, by domain name and by container path alike).
pref_keys() {
  local mode="$1" file="$2" domain="$3" keys="$4" live key value rc=0
  if [ "$mode" = "restore" ]; then
    while IFS= read -r -d '' key && IFS= read -r -d '' value; do
      defaults write "$domain" "$key" "$value" || rc=1
    done < <(/usr/bin/python3 - "$file" "$keys" <<'PY'
import plistlib, sys
repo = plistlib.load(open(sys.argv[1], "rb"))
keys = [k.strip() for k in sys.argv[2].split(",") if k.strip()]
for k in keys:
    if k not in repo:
        continue
    doc = plistlib.dumps(repo[k], fmt=plistlib.FMT_XML).decode()
    fragment = doc.split('<plist version="1.0">', 1)[1].rsplit("</plist>", 1)[0].strip()
    sys.stdout.write(k + "\0" + fragment + "\0")
PY
    )
    return $rc
  fi
  live=$(mktemp)
  defaults export "$domain" "$live" 2> /dev/null || rm -f "$live"
  /usr/bin/python3 - "$mode" "$file" "$live" "$keys" <<'PY' || { rm -f "$live"; return 1; }
import os, plistlib, sys
mode, repo, live = sys.argv[1], sys.argv[2], sys.argv[3]
keys = [k.strip() for k in sys.argv[4].split(",") if k.strip()]
current = plistlib.load(open(live, "rb")) if os.path.exists(live) else {}
if mode == "save":
    picked = {k: current[k] for k in keys if k in current}
    if not picked:
        sys.exit(1)
    os.makedirs(os.path.dirname(repo), exist_ok=True)
    plistlib.dump(picked, open(repo, "wb"), sort_keys=True)
PY
  rm -f "$live"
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

  local keys flags
  while IFS='|' read -r rel domain keys flags; do
    [ -f "$DOTFILES_DIR/$rel" ] || continue
    if [ "$flags" = sandboxed ] && [ ! -d "$HOME/Library/Containers/$domain" ]; then
      warn "$domain: open the app once and quit it, then rerun this step. Skipping..."
      continue
    fi
    info "Restoring selected preferences for $domain (quit the app first)"
    pref_keys restore "$DOTFILES_DIR/$rel" "$domain" "$keys"
  done < <(dotfile_pref_keys)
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
