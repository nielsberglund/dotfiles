#!/usr/bin/env bash
# Install the VS Code extensions in vscode/extensions.txt.
# Pass --export to instead refresh that list from the installed VS Code.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/utils.sh"
. "$SCRIPT_DIR/vscode.sh"

if [ "$1" = "--export" ]; then
  export_vscode_extensions
else
  install_vscode_extensions
fi
