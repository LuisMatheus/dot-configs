#!/usr/bin/env bash
set -euo pipefail
unset CDPATH

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_DIR="$(dirname -- "$SCRIPT_DIR")"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
BIN_DIR="$HOME/.local/bin"

git -C "$REPO_DIR" submodule update --init --recursive -- nvim
mkdir -p "$CONFIG_DIR" "$BIN_DIR"

for target in "$CONFIG_DIR/nvim" "$BIN_DIR/nvim"; do
	if [[ -e "$target" && ! -L "$target" ]]; then
		mv -- "$target" "$target.backup.$(date +%s)"
	fi
done

ln -sfn -- "$REPO_DIR/nvim" "$CONFIG_DIR/nvim"
ln -sfn -- "$SCRIPT_DIR/nvim" "$BIN_DIR/nvim"
