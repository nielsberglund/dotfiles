---
name: dotfiles-backup
description: Back up this Mac's settings into the dotfiles repo before a reformat, review what changed and what would still be lost, then commit and push. Use when the user asks to back up, save their settings or dotfiles, or prepare the Mac for reformatting.
---

# Dotfiles backup

Runs `backup.sh` from the repo root (`~/repos/dotfiles`), reviews the result with the user, then commits
and pushes. See CLAUDE.md for what the repo manages.

## Steps

1. **Run the backup without committing.** From the repo root:
   ```sh
   ./backup.sh --no-commit
   ```
   Use a 10-minute timeout; `brew bundle dump` and the repo scan are slow. It needs no sudo.
   It pulls first; if the pull fails, stop and show the user why.

2. **Review what changed.** Run `git status --short` and `git diff --stat`, and look closer at:
   - `Brewfile`: lines under a new `# Added by backup.sh on <date>` heading. Point out any that look like a
     renamed duplicate of an existing entry (the script warns about this), and anything that looks
     machine-specific or temporary. Ask before removing anything.
   - New files under `gitrepos/`, `vscode/profiles/`, `mac-workflows/`, `rex/`, `iterm2/`, `office/`.
   - Anything that looks like a secret (tokens, keys, `.env`, credentials). Never commit those; flag them.

3. **Report the warnings.** The script ends with "Backup finished with N warning(s)" and a list: repos with
   uncommitted changes, stashes, or unpushed branches; repos without an `origin`; profiles it could not save.
   List each one for the user. These are about *other* repos, so don't fix them unless asked.
   Also repeat its "Not covered by this script" list (SSH/GPG keys, documents, licences).

4. **Commit and push, with the user's go-ahead.** Show a short summary of the changes and ask whether to commit
   and push. On yes:
   ```sh
   git add -A
   git commit -m "Backup before reformat: <computer name>, <date>"
   git push origin main
   ```
   Commit on `main` (this repo has no branches). Confirm the push landed (`git status -sb` shows no "ahead").

## Notes

- `backup.sh` without `--no-commit` prompts on the terminal; don't run it that way from Claude Code.
- If the user only wants part of the backup (for example "just refresh the Brewfile"), source the libraries and
  call that one function instead, e.g.
  `bash -c '. scripts/utils.sh; . scripts/symlinks.sh; . scripts/vscode.sh; . scripts/backup.sh; backup_brewfile'`.
