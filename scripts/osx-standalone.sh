#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/utils.sh"
. "$SCRIPT_DIR/osx.sh"

ensure_sudo
setup_osx
