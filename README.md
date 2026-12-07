# dotfiles
Repo for setup scripts, settings, etc.

## Before Reformatting

In Claude Code, from the repo root, ask Claude to back up your settings (or type `/dotfiles-backup`). It runs the backup script, goes through the changes and warnings with you, and commits and pushes when you say so.

Or run the backup script yourself from the repo root:

```sh
$ ./backup.sh          # asks before committing
$ ./backup.sh --yes    # commits and pushes without asking
```

It:

* Copies any settings file that is no longer symlinked into the repo, and links it again.
* Exports the Office preferences and the selected Rex settings.
* Saves every VS Code profile's settings, and refreshes `vscode/extensions.txt`.
* Adds installed Homebrew/App Store packages missing from the `Brewfile`. Commented-out entries are left alone.
* Copies the Finder Quick Actions in `~/Library/Services` to `mac-workflows/`.
* Adds repos in `~/repos` that are missing from `gitrepos/*.list`. Repos directly in `~/repos` go in `gitrepos/root.list`.
* Warns about repos with uncommitted changes, stashes or unpushed commits.
* Commits and pushes the dotfiles repo.

Deal with every warning it prints at the end before you reformat. SSH keys and documents are not covered.

## Installation

You first need to install XCode command line tools from your shell:

``` sh
$ xcode-select --install
```
**Code Snippet 1:** *Install XCode*

When running the code in *Code Snippet 1* you will be presented with some installation dialogs. Just follow their prompts and when the installation have succeeded you can reboot. This may not be absolutely necessary, but do it just to be on the "safe side".

You now have the base requirement, and you can continue to the main installation script, which is `bootstrap`. This script:

* Installs `homebrew`.
* Using `homebrew` installs `git`.
* Clones the `dotfiles` repo which contains the various scripts, settings, etc.

You run the `bootstrap` script like so:
```sh
$ curl -s https://raw.githubusercontent.com/nielsberglund/dotfiles/main/bootstrap | bash
```
**Code Snippet 2:** *Executing the Bootstrap Script*

In *Code Snippet 2* you see how we use `curl` to execute the script, and how we pipe it to the `bash` command.

When `bootstrap` has run you are ready to continue. However, before you do that you need to clone a private repo so that `git-credential-manager` will run and store the credentials:

```sh
git clone https://github.com/nielsberglund/credrepo.git
```
**Code Snippet 3:** *Clone Private Repo for GCM*

You run the code from the `repos` directory. When you have done that you can continue with the installation.

### Installation of the Rest with Claude Code

`bootstrap` also installs Claude Code. Sign in to the App Store, and give Terminal **Full Disk Access** (**System Settings > Privacy & Security > Full Disk Access**), then quit and reopen Terminal. Without it, the setup can't write the preferences of sandboxed apps such as TextEdit and Folders. Then:

```sh
$ cd ~/repos/dotfiles && claude
```

Ask Claude to run the dotfiles setup (or type `/dotfiles-setup`). It runs the steps one at a time with `scripts/step.sh` and reports on each. When a step needs administrator access, a macOS dialog asks for your password; it goes straight to `sudo`, not to Claude.

### Installation of the Rest

There are two ways to install the rest of the stuff:

* Run the `setup.sh` script in the root of the cloned `dotfiles` repository. (You do this if you feel lucky.)
* Switch to `scripts` directory and run the scripts individually (`xxx-standalone.sh`). (You do this if you want to be in control.)

Before you do either of the above you need to allow execution of the scripts. You do that in the `scripts` folder like so:

```sh
$ chmod 755 ./*.sh ../setup.sh
```

The scripts find the repo relative to their own location, so you can run them from any directory.

Either way, the terminal you run them from needs **Full Disk Access** (see above), or the TextEdit and Folders preferences fail with "Could not write domain".

If you run the individual scripts you should run them in the following order:

1. `osx-standalone.sh`
1. `fonts-standalone.sh`
1. `brew-standalone2.sh`
1. `symlinks-standalone.sh`
1. `vscode-standalone.sh`

### VS Code Extensions

The extensions to install are listed in `vscode/extensions.txt`, one id per line, taken from the installed VS Code. When you add or remove extensions, refresh the list and commit it:

```sh
$ ./scripts/vscode-standalone.sh --export
```

### VS Code Profiles

Each folder in `vscode/profiles/` holds the `settings.json` for the VS Code profile with the same name (currently `demo`, for presentations). The symlink step links it into that profile. VS Code gives every profile a random folder id, so create the profile in VS Code (**Profiles > New Profile**, named `demo`) before running the symlink step. If the profile doesn't exist yet, the step skips it with a warning.

### Rex

`rex/init.lua` is the Rex config, linked to `~/.config/rex/init.lua` by the symlink step. It binds cmd+k to clear the terminal (the session picker is on shift+cmd+k) and adds the display modes that replace the iTerm2 `Default` and `demo` profiles:

* alt+cmd+p switches between them.
* alt+cmd+- sets Normal Mode (18pt).
* alt+cmd+= sets Presentation Mode (26pt).

After editing it, choose **Reload Config** in Rex.

Rex keeps its layout (sidebar on the left, vertical tabs) and its light and dark themes in its app preferences, `com.superlogical.rex`, not in `init.lua`. That domain is mostly window positions, session state and the server list, so only the keys listed in `dotfile_pref_keys` in `scripts/symlinks.sh` are kept, in `rex/com.superlogical.rex.plist`. `backup.sh` saves them and the symlink step merges them back. To track another Rex setting, add its key to that list.

### Folders

The settings of the Folders file manager (sorting, columns, hidden files, sidebar, toolbar, "Open with" apps and terminal) are kept in `folders/com.minttype.folders.plist`, the same way as the Rex settings above. Folders is an App Store app and sandboxed, so open it once and quit it before the symlink step, or that step skips it with a warning. Favorites and folder-access grants aren't kept: they're tied to this Mac, so add them again in Folders.

### Claude Code Memory

`claude/memory/` holds Claude Code's memory for sessions started in `~/.config/rex`, linked into `~/.claude/projects/` by the symlink step, so it stays current and comes back after a reformat. The repo is public: `reformat-open-items.md` is in `.gitignore` and stays on the Mac.

## Manual Installs/Settings

### Hugo/GitHub Repos

When cloning the nielsberglund.com and aimldatadurban.org repos, use:

`git clone --recurse-submodules https://github.com/nielsberglund/nielsblogsource.git`

### Magnifier

In Settings/Accessibility Zoom:

* Enable: "Use keyboard shortcuts to zoom"
* Enable: "Use trackpad gesture to zoom"

In Advanced "Zoomed images moves":

* Enable "Continiously with pointer"








