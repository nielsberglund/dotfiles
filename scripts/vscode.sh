#!/usr/bin/env bash
# Library: VS Code extension helpers. Source after utils.sh.
#
# vscode/extensions.txt holds one extension id per line, taken from the
# installed VS Code. Refresh it with export_vscode_extensions (or
# `code --list-extensions > vscode/extensions.txt`) after adding/removing
# extensions.

VSCODE_EXTENSIONS_FILE="$DOTFILES_DIR/vscode/extensions.txt"

install_vscode_extensions() {
  if ! command -v code &> /dev/null; then
    err "'code' command not found. Install VS Code (brew) first."
    return 1
  fi

  local installed ext
  installed=$(code --list-extensions | tr '[:upper:]' '[:lower:]')

  while IFS= read -r ext || [ -n "$ext" ]; do
    ext="${ext%%$'\r'}"
    [[ -z "${ext// }" || "$ext" == \#* ]] && continue
    if grep -qx "$(tr '[:upper:]' '[:lower:]' <<< "$ext")" <<< "$installed"; then
      warn "$ext already installed. Skipping..."
    elif code --install-extension "$ext" &> /dev/null; then
      success "Installed $ext"
    else
      err "Failed to install $ext"
    fi
  done < "$VSCODE_EXTENSIONS_FILE"
}

export_vscode_extensions() {
  local list
  list=$(code --list-extensions 2>/dev/null)
  if [ -z "$list" ]; then
    err "VSCode reported no extensions; keeping the existing $VSCODE_EXTENSIONS_FILE."
    return 1
  fi
  echo "$list" > "$VSCODE_EXTENSIONS_FILE"
  success "Wrote $(grep -c . "$VSCODE_EXTENSIONS_FILE") extensions to $VSCODE_EXTENSIONS_FILE"
}
