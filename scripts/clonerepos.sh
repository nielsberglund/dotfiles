#!/usr/bin/env bash
# Library: defines clone_repos. Source after utils.sh.
#
# Every gitrepos/<name>.list file is cloned into ~/repos/<name>/, except
# gitrepos/root.list, which is cloned straight into ~/repos/.
# Lines starting with # and blank lines are skipped.

clone_repos() {
  local repo_root="$HOME/repos"
  local file folder dest repo

  for file in "$DOTFILES_DIR"/gitrepos/*.list; do
    [ -f "$file" ] || continue
    folder=$(basename "$file" .list)
    if [ "$folder" = "root" ]; then
      dest="$repo_root"
    else
      dest="$repo_root/$folder"
    fi
    info "Making folder $dest and cloning repositories..."
    mkdir -p "$dest"

    while IFS= read -r repo || [ -n "$repo" ]; do
      repo="${repo%%$'\r'}"
      [[ -z "${repo// }" || "$repo" == \#* ]] && continue

      local name
      name=$(basename "$repo" .git)
      if [ -d "$dest/$name" ]; then
        warn "Repo: $repo already exists. Skipping..."
        continue
      fi

      info "About to clone $repo"
      if git -C "$dest" clone "$repo" &> /dev/null; then
        success "Cloned $repo"
      else
        err "Failed to clone $repo"
      fi
    done < "$file"

    success "Finished cloning repositories in file $(basename "$file")"
  done
}
