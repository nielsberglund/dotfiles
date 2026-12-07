---
name: dotfiles-setup
description: Set up a freshly reformatted Mac from the dotfiles repo after bootstrap has run - Homebrew packages, fonts, macOS defaults, symlinked settings, VS Code extensions and git repos. Use when the user asks to set up, install or restore their Mac, or to run the dotfiles setup.
---

# Dotfiles setup

Runs the steps of `setup.sh` one at a time with `scripts/step.sh`, so each can be checked before the next.
Work from the repo root, `~/repos/dotfiles`. See CLAUDE.md for what each part manages.

## Before starting

Confirm with the user, in one message, before running anything:
- `bootstrap` has run (Homebrew, git, Git Credential Manager and Claude Code are installed).
- They are signed in to the **App Store**; the Brewfile installs App Store apps with `mas`.
- Some steps need their password: a macOS dialog titled "Dotfiles setup" will ask for it. Typing it there
  sends it straight to `sudo`; never ask for the password in the chat, and never pass it on a command line.
- The macOS defaults step changes system settings and restarts Finder and the Dock.

Then check that the terminal running this session has **Full Disk Access**: `ls ~/Library/Safari > /dev/null`
fails with "Operation not permitted" without it. It's needed to write the preferences of sandboxed apps
(TextEdit in the `osx` step, Folders in `symlinks`); without it they fail with "Could not write domain".
If it's missing, open the settings page with
`open "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles"`, ask the user to turn it on
for their terminal app (Terminal on a fresh Mac), quit and reopen it, and resume with
`cd ~/repos/dotfiles && claude --continue`. Stop there: nothing else works until the terminal restarts.

Then sign in to GitHub through Git Credential Manager, so private repos can be cloned later. Run
`git clone https://github.com/nielsberglund/credrepo.git` in `~/repos` and tell the user a browser
window will ask them to sign in. If it is already cloned, skip this.

## Steps

Run each with `scripts/step.sh <step>` from the repo root, in this order. After each, read the output,
tell the user in a line or two how it went, and fix or report failures before moving on. Steps are safe to rerun.

1. `brew`: installs everything in `Brewfile`. Can take well over 10 minutes: run it in the background and
   wait for it. Expect a few password dialogs (cask installers). A failed cask doesn't stop the others;
   list the failures at the end and offer to retry them with `brew install --cask <name>`.
2. `fonts`: copies `Fonts/*.ttf` into `~/Library/Fonts`.
3. `osx`: macOS defaults. Asks for the password once.
4. `symlinks`: links the dotfiles, imports Office preferences, restores the selected Rex and Folders
   preference keys, links VS Code profiles, installs Quick Actions. Before running it, open Folders once
   (`open -a Folders`), let the user grant it any access it asks for, then quit it
   (`osascript -e 'quit app "Folders"'`): it's sandboxed, so its preferences only have somewhere to go once it
   has run, and it must be closed while they're restored. If the
   step warns that `com.minttype.folders` was skipped, do this and rerun it. A VS Code profile that doesn't exist yet is
   skipped with a warning: tell the user to create it in VS Code (**Profiles > New Profile**, e.g. `demo`)
   and rerun this step.
5. `vscode`: installs the extensions in `vscode/extensions.txt`. Needs `code` on PATH (installed by the brew step).
6. `repos`: clones `gitrepos/*.list` into `~/repos/`. Report repos that failed to clone.

## Rex

Rex isn't in the Brewfile. If `/Applications/Rex.app` is missing, tell the user to install Rex; its config
(`~/.config/rex/init.lua`) and preferences are already in place from the symlinks step. Once Rex is running,
check the config as CLAUDE.md describes.

## Finish

Summarise what ran, what failed, and what's left by hand:
- Manual settings in README.md under "Manual Installs/Settings" (Zoom/Magnifier, Hugo repos with submodules).
- Restart the Mac: some defaults only apply after one. Don't restart it yourself; tell the user to.
