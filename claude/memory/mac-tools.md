---
name: mac-tools
description: "Which apps the user relies on day to day (terminal, file manager, editors) and how their dotfiles back them up and restore them via Claude Code skills"
metadata:
  node_type: memory
  type: user
  originSessionId: 45c99ca9-5046-423e-9c19-436107d42897
  modified: 2026-12-06T17:38:15.760Z
---

The user (macOS, presents regularly, blogs and runs community repos in `~/repos`) uses:
- **Rex** as the terminal, replacing iTerm2 ([[rex-setup]]).
- **Folders** (App Store, `com.minttype.folders`, sandboxed) as the file explorer instead of Finder. Its settings are backed up as selected keys; favorites and folder-access grants are re-added by hand.
- **VS Code** (with a `demo` profile for presenting) and **Sublime Text** as editors.

Their plan for reformatting a Mac (set up 2026-12-06): `bootstrap` installs Homebrew, git and Claude Code, then they run Claude Code in `~/repos/dotfiles` and use the repo's `dotfiles-backup` / `dotfiles-setup` skills. They chose a macOS password dialog (SUDO_ASKPASS) for sudo, so Claude never handles the password, and the Homebrew cask for Claude Code. Details live in the repo's CLAUDE.md.

This memory folder is a symlink into the **public** dotfiles repo (`claude/memory/`, since 2026-12-06), so every memory written here gets committed by the next backup. Keep personal or sensitive details out of memory, or add the file to the repo's `.gitignore` as `reformat-open-items.md` is. See [[git-commit-push-workflow]], [[reformat-open-items]].
