#!/usr/bin/env bash
# sudo askpass helper: asks for the password in a macOS dialog and prints it.
# step.sh sets SUDO_ASKPASS to this file when there is no terminal (for example
# when Claude Code runs a setup step) and makes its sudo calls use -A, so the
# password goes from the dialog straight to sudo. Cancelling the dialog makes
# sudo fail.

prompt="${1:-Password:}"
/usr/bin/osascript - "$prompt" <<'APPLESCRIPT'
on run argv
  set reply to display dialog "Dotfiles setup needs administrator access (sudo)." & return & return & (item 1 of argv) ¬
    default answer "" with hidden answer with title "Dotfiles setup" with icon caution ¬
    buttons {"Cancel", "OK"} default button "OK"
  return text returned of reply
end run
APPLESCRIPT
