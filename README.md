# dotfiles
Repo for setup scripts, settings, etc.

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

### Installation of the Rest

There are two ways to install the rest of the stuff:

* Run the `setup.sh` script in the root of the cloned `dotfiles` repository. (You do this if you feel lucky.)
* Switch to `scripts` directory and run the scripts individually (`xxx-standalone.sh`). (You do this if you want to be in control.)

Before you do either of the above you need to allow execution of the scripts. You do that in the `scripts` folder like so:

```sh
$ chmod 755 ./*.sh ../setup.sh
```

The scripts find the repo relative to their own location, so you can run them from any directory.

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








