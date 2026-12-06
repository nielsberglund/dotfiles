#!/usr/bin/env bash
# Library: backup steps run by ../backup.sh before reformatting the Mac.
# Source after utils.sh, symlinks.sh and vscode.sh.

BACKUP_WARNINGS=()

backup_warn() {
  warn "$1"
  BACKUP_WARNINGS+=("$1")
}

# Copy a live file/folder into the repo (if it isn't already linked there)
# and replace it with a symlink, so later changes keep going to the repo.
capture_link() {
  local repo="$1" live="$2"

  if [ -L "$live" ] && [ "$live" -ef "$repo" ]; then
    success "Already linked: $live"
  elif [ -e "$live" ]; then
    info "Copying $live into the repo"
    if [ -d "$live" ]; then
      mkdir -p "$repo"
      cp -R "$live"/. "$repo"/
    else
      mkdir -p "$(dirname "$repo")"
      cp "$live" "$repo"
    fi
    link "$repo" "$live"
    success "Copied and linked: $live"
  else
    warn "Not present on this Mac, skipping: $live"
  fi
}

backup_links() {
  local rel live
  while IFS='|' read -r rel live; do
    capture_link "$DOTFILES_DIR/$rel" "$live"
  done < <(dotfile_links)
}

backup_plists() {
  local rel domain
  while IFS='|' read -r rel domain; do
    if defaults read "$domain" &> /dev/null; then
      mkdir -p "$(dirname "$DOTFILES_DIR/$rel")"
      defaults export "$domain" "$DOTFILES_DIR/$rel"
      success "Exported preferences: $domain"
    else
      warn "No preferences for $domain on this Mac, skipping"
    fi
  done < <(dotfile_plists)

  local keys flags
  while IFS='|' read -r rel domain keys flags; do
    if pref_keys save "$DOTFILES_DIR/$rel" "$domain" "$keys"; then
      success "Exported selected preferences: $domain"
    else
      warn "No preferences for $domain on this Mac, skipping"
    fi
  done < <(dotfile_pref_keys)
}

# Every VS Code profile, including new ones, ends up in vscode/profiles/<name>/.
backup_vscode_profiles() {
  local name dir
  while IFS='|' read -r name dir; do
    [ -n "$name" ] || continue
    if [[ "$name" == */* ]]; then
      backup_warn "VSCode profile '$name' has a / in its name. Back it up by hand."
      continue
    fi
    capture_link "$DOTFILES_DIR/vscode/profiles/$name/settings.json" "$dir/settings.json"
  done < <(vscode_profiles)
}

backup_vscode_extensions() {
  if command -v code &> /dev/null; then
    export_vscode_extensions || backup_warn "VSCode extension list not refreshed."
  else
    backup_warn "'code' command not found; VSCode extension list not refreshed."
  fi
}

# Append installed packages the Brewfile doesn't know about. Existing lines,
# comments and commented-out (deliberately excluded) entries are left alone.
backup_brewfile() {
  local dump added
  dump=$(mktemp)
  if ! brew bundle dump --force --file="$dump" &> /dev/null; then
    backup_warn "brew bundle dump failed; Brewfile not updated."
    rm -f "$dump"
    return
  fi

  added=$(/usr/bin/python3 - "$DOTFILES_DIR/Brewfile" "$dump" <<'PY'
import datetime, re, sys

TYPES = ("tap", "brew", "cask", "mas", "npm")
entry = re.compile(r'^\s*#?\s*(tap|brew|cask|mas|npm)\s+"([^"]+)"(.*)$')

def key(kind, name, rest):
    if kind == "mas":
        m = re.search(r"id:\s*(\d+)", rest)
        return ("mas", m.group(1) if m else name.lower())
    # Taps and fully qualified names: compare the short name, case-insensitively.
    return (kind, name.lower() if kind == "tap" else name.split("/")[-1].lower())

brewfile = open(sys.argv[1]).read()
known = set()
for line in brewfile.splitlines():
    m = entry.match(line)
    if m:
        known.add(key(*m.groups()))

new = []
for line in open(sys.argv[2]):
    line = line.rstrip("\n")
    m = entry.match(line)
    if m and not line.lstrip().startswith("#") and key(*m.groups()) not in known:
        new.append(line)

if new:
    with open(sys.argv[1], "a") as f:
        if not brewfile.endswith("\n"):
            f.write("\n")
        f.write(f"\n# Added by backup.sh on {datetime.date.today()}\n")
        f.write("\n".join(new) + "\n")
print("\n".join(new))
PY
)
  rm -f "$dump"

  if [ -n "$added" ]; then
    success "Added to Brewfile:"
    sed 's/^/    /' <<< "$added"
    warn "Check the Brewfile for renamed packages that are now listed twice."
  else
    success "Brewfile already lists everything installed"
  fi
}

backup_quick_actions() {
  local wf
  mkdir -p "$DOTFILES_DIR/mac-workflows"
  for wf in "$HOME"/Library/Services/*.workflow; do
    [ -d "$wf" ] || continue
    rm -rf "$DOTFILES_DIR/mac-workflows/$(basename "$wf")"
    cp -R "$wf" "$DOTFILES_DIR/mac-workflows/"
    success "Copied Quick Action: $(basename "$wf" .workflow)"
  done
}

# The repos clone_repos would restore: folders in ~/repos map to
# gitrepos/<folder>.list, repos directly in ~/repos to gitrepos/root.list.
repo_list_for() {
  local repo="$1" parent
  parent=$(dirname "$repo")
  if [ "$parent" = "$HOME/repos" ]; then
    echo "$DOTFILES_DIR/gitrepos/root.list"
  else
    echo "$DOTFILES_DIR/gitrepos/$(basename "$parent").list"
  fi
}

all_repos() {
  local d r
  for d in "$HOME"/repos/*/; do
    d="${d%/}"
    if [ -d "$d/.git" ]; then
      echo "$d"
    else
      for r in "$d"/*/; do
        [ -d "$r/.git" ] && echo "${r%/}"
      done
    fi
  done
}

normalize_url() {
  local u="${1%.git}"
  echo "${u%/}" | tr '[:upper:]' '[:lower:]'
}

# Add any repo missing from the clone lists, and flag work that only exists on
# this Mac: uncommitted changes, stashes, and unpushed commits or branches.
backup_repos() {
  local repo url list name ref upstream track dirty stashes known

  while IFS= read -r repo; do
    name="${repo#$HOME/repos/}"
    [ "$repo" -ef "$DOTFILES_DIR" ] && continue

    url=$(git -C "$repo" remote get-url origin 2>/dev/null)
    if [ -z "$url" ]; then
      backup_warn "$name has no 'origin' remote. Its contents exist only on this Mac."
    else
      list=$(repo_list_for "$repo")
      known=0
      if [ -f "$list" ]; then
        while IFS= read -r line || [ -n "$line" ]; do
          [ "$(normalize_url "$line")" = "$(normalize_url "$url")" ] && known=1
        done < "$list"
      fi
      if [ "$known" = 0 ]; then
        [ -s "$list" ] && [ -n "$(tail -c1 "$list")" ] && echo >> "$list"
        echo "$url" >> "$list"
        success "Added $name to gitrepos/$(basename "$list")"
      fi
    fi

    dirty=$(git -C "$repo" status --porcelain 2>/dev/null | wc -l | tr -d ' ')
    [ "$dirty" != 0 ] && backup_warn "$name has $dirty uncommitted change(s)."

    stashes=$(git -C "$repo" stash list 2>/dev/null | wc -l | tr -d ' ')
    [ "$stashes" != 0 ] && backup_warn "$name has $stashes stash(es)."

    while IFS='|' read -r ref upstream track; do
      if [ -z "$upstream" ]; then
        backup_warn "$name: branch '$ref' has never been pushed."
      elif [[ "$track" == *ahead* ]]; then
        backup_warn "$name: branch '$ref' has unpushed commits ($track)."
      fi
    done < <(git -C "$repo" for-each-ref --format='%(refname:short)|%(upstream:short)|%(upstream:track)' refs/heads)
  done < <(all_repos)
}

# Commit everything in the dotfiles repo and push it. Pass "yes" to skip the
# confirmation prompt.
commit_and_push() {
  local assume_yes="$1" answer

  cd "$DOTFILES_DIR" || return 1
  git add -A

  if git diff --cached --quiet; then
    success "Nothing new to commit in dotfiles."
  else
    info "Changes to commit:"
    git status --short
    if [ "$assume_yes" != "yes" ]; then
      read -r -p "Commit and push these changes? [y/N] " answer
      if [[ ! "$answer" =~ ^[Yy] ]]; then
        git reset -q
        backup_warn "Not committed: the changes are still in $DOTFILES_DIR."
        return 1
      fi
    fi
    git commit -q -m "Backup before reformat: $(scutil --get ComputerName 2>/dev/null || hostname), $(date '+%Y-%m-%d %H:%M')" \
      && success "Committed."
  fi

  if git push -q origin HEAD && [ -z "$(git rev-list '@{u}..HEAD' 2>/dev/null)" ]; then
    success "Pushed to $(git rev-parse --abbrev-ref '@{u}')."
  else
    backup_warn "Push failed: the dotfiles changes are NOT on GitHub yet."
    return 1
  fi
}
