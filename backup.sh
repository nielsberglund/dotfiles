#!/usr/bin/env bash
# Run before reformatting the Mac. Copies settings into this repo, makes sure
# they're symlinked, refreshes the package/extension/repo lists, commits and
# pushes, then lists anything that would still be lost.
#
#   ./backup.sh          ask before committing
#   ./backup.sh --yes    commit and push without asking
#   ./backup.sh --no-commit   leave the changes uncommitted (the dotfiles-backup
#                             skill reviews them with you, then commits)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/scripts" && pwd)"

. "$SCRIPT_DIR/utils.sh"
. "$SCRIPT_DIR/symlinks.sh"
. "$SCRIPT_DIR/vscode.sh"
. "$SCRIPT_DIR/backup.sh"

ASSUME_YES=no
COMMIT=yes
for arg in "$@"; do
  case "$arg" in
    --yes|-y) ASSUME_YES=yes ;;
    --no-commit) COMMIT=no ;;
    *) err "Unknown option: $arg"; exit 2 ;;
  esac
done

step() {
  echo
  info "$1"
  info "################################################################################"
}

main() {
  step "Updating dotfiles from GitHub"
  if ! git -C "$DOTFILES_DIR" pull -q --rebase --autostash; then
    err "git pull failed. Fix that first, then rerun."
    exit 1
  fi
  success "Up to date"

  step "Dotfiles (copy into repo and symlink)"
  backup_links

  step "App preferences"
  backup_plists

  step "VSCode profiles"
  backup_vscode_profiles

  step "VSCode extensions"
  backup_vscode_extensions

  step "Brewfile"
  backup_brewfile

  step "Finder Quick Actions"
  backup_quick_actions

  step "Git repos"
  backup_repos

  if [ "$COMMIT" = yes ]; then
    step "Commit and push dotfiles"
    commit_and_push "$ASSUME_YES"
  else
    step "Changes left uncommitted (--no-commit)"
    git -C "$DOTFILES_DIR" status --short
  fi

  echo
  if [ ${#BACKUP_WARNINGS[@]} -eq 0 ]; then
    success "Backup finished with no warnings."
  else
    err "Backup finished with ${#BACKUP_WARNINGS[@]} warning(s). Deal with these before reformatting:"
    printf '    - %s\n' "${BACKUP_WARNINGS[@]}"
  fi

  echo
  info "Not covered by this script; check by hand:"
  printf '    - %s\n' \
    "SSH and GPG keys (~/.ssh, ~/.gnupg)" \
    "Files in Desktop, Documents and Downloads that aren't in iCloud/OneDrive" \
    "Anything else outside ~/repos you want to keep (Docker volumes, conda envs, local databases)" \
    "Licence keys and app sign-ins"
}

main
