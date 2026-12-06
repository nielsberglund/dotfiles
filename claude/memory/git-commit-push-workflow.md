---
name: git-commit-push-workflow
description: "In ~/repos/dotfiles the user commits straight to main, reviews changes first, then says \"commit and push\""
metadata:
  node_type: memory
  type: feedback
  originSessionId: 45c99ca9-5046-423e-9c19-436107d42897
  modified: 2026-12-06T17:33:46.357Z
---

In the dotfiles repo (`~/repos/dotfiles`), commit directly on `main` (no feature branches), and only when asked. The user wants to see what changed first, then usually answers "commit and push" in one go.

**Why:** It's a personal repo whose own `backup.sh` commits to main. Through 2026-12-06 the user always reviewed the summary before approving; early on commit and push were separate asks, later they were combined.

**How to apply:** Finish the change, summarise it, say it's uncommitted, and ask "commit and push?" as one question. Don't commit unprompted, even for small follow-ups. When a backup rehearsal's only change is undone (e.g. a Brewfile line made moot), say there's nothing to commit instead of making an empty commit. See [[rex-setup]], [[mac-tools]].
