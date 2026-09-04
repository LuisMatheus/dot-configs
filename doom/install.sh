#!/bin/bash

HOME_DIR=/home/$USER
CONFIG_HOME="$HOME"/.config
CUR_DIR="$(
	cd -- "$(dirname "$0")" >/dev/null 2>&1
	pwd -P
)"

#clone doom emacs
if [[ ! -d "$CONFIG_HOME/emacs" ]]; then
    echo "Cloning Doom Emacs..."
    git clone --depth 1 https://github.com/doomemacs/doomemacs "$CONFIG_HOME/emacs"
fi

#install doom emacs
echo "Installing Doom Emacs..."
"$CONFIG_HOME/emacs/bin/doom" install