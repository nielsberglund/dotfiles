# CLAUDE.md

Personal macOS dotfiles: scripts that set up a fresh Mac, and a backup script that
pulls the current Mac's settings back into this repo before a reformat. See README.md
for the user-facing steps.

## Layout

- `bootstrap`: run via curl on a fresh Mac; installs Homebrew and git, clones this repo to `~/repos/dotfiles`.
- `setup.sh`: sources `scripts/*.sh` libraries and runs each step (brew, fonts, macOS defaults, symlinks, VS Code, clone repos) with a pause between them.
- `backup.sh`: sources `scripts/backup.sh`; copies settings into the repo, refreshes lists, then commits and pushes.
- `scripts/<x>.sh` are libraries (functions only, source after `utils.sh`); `scripts/<x>-standalone.sh` run one step on its own.
- `scripts/step.sh <step>`: runs one setup step (brew fonts osx symlinks vscode repos) with no prompts; used by the
  setup skill. Without a terminal it sets `SUDO_ASKPASS=scripts/askpass.sh`, a macOS password dialog, and wraps
  `sudo` as `sudo -A`: plain `sudo` ignores `SUDO_ASKPASS` and fails with no terminal (Homebrew adds `-A` itself;
  `mas` calls `/usr/bin/sudo` without it, so `install_mas_apps` runs `mas install` under our `sudo` before `brew bundle`).
  New code that needs sudo from Claude Code must go through `step.sh` or use `sudo -A`. Never ask for or handle
  the password yourself.
- `.claude/skills/dotfiles-backup` and `dotfiles-setup`: the skills for backing up before a reformat
  (`./backup.sh --no-commit`, review, then commit) and setting up a fresh Mac after `bootstrap`, which installs Claude Code.
- `scripts/utils.sh`: `DOTFILES_DIR`, `info`/`success`/`warn`/`err`, `link` (replaces the target with a symlink, creating parents).

## The lists in `scripts/symlinks.sh` drive both setup and backup

Add a managed file or setting by adding a line to one list; setup and backup both pick it up.

- `dotfile_links`: `"<repo path>|<live path>"`, symlinked. Backup copies a live file back in if it is no longer a link.
- `dotfile_plists`: `"<repo path>|<defaults domain>"`, whole domain via `defaults export`/`import`.
  Never symlink a `.plist`: cfprefsd replaces the link with a real file and changes stop reaching the repo.
- `dotfile_pref_keys`: `"<repo path>|<domain>|<comma-separated keys>[|sandboxed]"`, only those keys, via
  `pref_keys save|restore`. Restore merges into the live domain and leaves other keys alone. Use this for apps whose
  domain is mostly per-machine state (Rex, Folders). `defaults` reaches a sandboxed app's container preferences,
  but only once the container exists (the app has been opened), hence the `sandboxed` flag, which makes setup
  skip with a warning until then. Keys may contain spaces, not commas. Restore writes each key with
  `defaults write`: `defaults import` exits 0 but writes nothing to a sandboxed app's domain. The app must be
  quit while restoring, or it writes its own values back over them.

## Other managed pieces

- `Brewfile`: backup appends newly installed packages; commented-out entries mean "deliberately not installed", leave them.
- `vscode/extensions.txt` (one id per line) and `vscode/profiles/<name>/settings.json`, linked into the VS Code
  profile of the same name, looked up in `storage.json` (the profile must exist first).
- `gitrepos/<name>.list` clones into `~/repos/<name>/`; `root.list` clones into `~/repos/`.
  Only `*.list` files are cloned; the `*.txt` files there are repo lists the scripts ignore (rename one to
  `.list` to have it cloned).
- `claude/memory/`: Claude Code's memory for sessions started in `~/.config/rex`, linked into
  `~/.claude/projects/<slug>/memory`, so memory written there lands in this public repo. Keep anything private
  out of it, or add the file to `.gitignore` as `reformat-open-items.md` is.
- `mac-workflows/*.workflow`: Finder Quick Actions copied to `~/Library/Services`.
- `ads/` (Azure Data Studio) is retired, kept for reference only. iTerm2 was replaced by Rex and removed;
  its old preferences are in git history.

## Rex (terminal; replaced iTerm2)

- `rex/init.lua` is linked to `~/.config/rex/init.lua`. It sets cmd+k to clear the terminal (session picker on
  shift+cmd+k) and font-size display modes standing in for the old iTerm2 profiles: 18pt normal, 26pt
  presentation, toggled with alt+cmd+p. `~/.config/rex/display_mode` is runtime state, not tracked.
- Layout and themes live in the app's preferences, not `init.lua`: the `Workspace.*` keys listed in
  `dotfile_pref_keys`, stored in `rex/com.superlogical.rex.plist`. Font size is deliberately not tracked.
- Validate after editing `init.lua`, using the full binary path (a bare `rex` may be something else):
  ```sh
  REX='/Users/nielsb/Library/Application Support/com.superlogical.rex/RexServer/Versions/2275/Rex Server.app/Contents/MacOS/rex'
  REX_CONFIG="$HOME/.config/rex/init.lua" "$REX" config check
  "$REX" -S 'unix:///Users/nielsb/Library/Application%20Support/rex/server.sock' config reload
  ```
  The versioned path changes when Rex updates. Client actions (font size, etc.) can't be run from the CLI
  while Rex's Remote Control setting is off.

## Conventions

- Scripts are bash, run with macOS's own `/usr/bin/python3` for anything JSON/plist; keep them idempotent
  and safe to rerun.
- Check scripts with `bash -n`. Test anything that writes preferences against a throwaway domain
  (e.g. `com.example.dotfiles-test`), not the live app's.
- Work is committed directly on `main`. Commit and push only when asked.
