---
name: rex-setup
description: "User's Rex terminal decisions (cmd+k, presentation toggle, what's backed up, Rex as the terminal for other apps) and how they're tracked in dotfiles"
metadata:
  node_type: memory
  type: project
  originSessionId: 45c99ca9-5046-423e-9c19-436107d42897
  modified: 2026-12-06T17:33:51.457Z
---

User migrated from iTerm2 to Rex on 2026-12-06 and then removed iTerm2 entirely (uninstalled, dropped from Brewfile backup and repo). Decisions they made:
- cmd+k clears the terminal (their choice over Rex's session picker); picker moved to shift+cmd+k.
- iTerm2 "Default" (18pt) and "demo" (26pt) profiles became Rex display modes; they wanted a single toggle (alt+cmd+p) on top of the fixed keys. Used for presenting.
- Back up Rex layout keys (sidebar on the left, vertical tabs) and theme keys, but not font size, since the toggle changes it constantly. Rex app prefs are not exported wholesale (mostly window/session state).
- Rex is the terminal other apps open: VS Code `terminal.external.osxExec: "Rex.app"` and Folders' `terminalAppPath`. Verified `open -a Rex.app <dir>` opens a new Rex terminal in that dir; VS Code's debug `externalTerminal` console only supports Terminal/iTerm, so it won't use Rex.

`~/.config/rex/init.lua` is a symlink into `~/repos/dotfiles/rex/`; the repo's CLAUDE.md documents the mechanics. Rex's Remote Control setting is off, so `rex do` of client actions fails from the CLI; verify via config check/reload/keymap instead. Rex isn't in the Brewfile (no known cask). See [[git-commit-push-workflow]], [[mac-tools]].
