---
name: check-before-quitting-apps
description: "Before uninstalling or quitting a GUI app for the user, check whether it is running and what is running inside it"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 45c99ca9-5046-423e-9c19-436107d42897
  modified: 2026-12-06T17:34:03.249Z
---

Before uninstalling, quitting or killing an app, check first (pgrep, child processes) and report what would be lost; don't combine the check and the action in one command.

**Why:** On 2026-12-06 I uninstalled iTerm2 in the same command as the running-check; it turned out to have a shell with another Claude Code session open. Nothing was lost (the running app keeps working until quit), and the user quit it themselves after I flagged the session.

**How to apply:** Run the check, look at the result, and if anything is open (shells, agents, unsaved work), tell the user and let them decide before acting. See [[mac-tools]].
