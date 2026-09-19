#!/bin/bash

#setup homebrew
if ! command -v brew &>/dev/null; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
if [[ -f /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -f /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
fi

brew update

#install dependencies
brew install gcc emacs neovim node python3 unzip btop rust ripgrep fd fzf bat \
	eza curl cmake minikube lazygit git
brew install --cask docker alacritty

HOME_DIR=$HOME
CONFIG_HOME="$HOME"/.config
CUR_DIR="$(
	cd -- "$(dirname "$0")" >/dev/null 2>&1
	pwd -P
)"

#autogit (skipped on macOS: systemd/launchd units not provided)
if command -v systemctl &>/dev/null; then
    target_subfolder="autogit"
    install_script="$target_subfolder/install.sh"
    if [[ -f "$install_script" ]]; then
        echo "Executing $install_script in $target_subfolder"
        (cd "$target_subfolder" && chmod +x "./install.sh" && bash "./install.sh")
    fi
else
    echo "Skipping autogit (systemd not available on macOS)"
fi

#Init submodules (clone the doom config)
git -C "$CUR_DIR" submodule update --init --recursive

#Links
ln -sfvr .bashrc "$HOME_DIR"
ln -sfvr ./doom "$CONFIG_HOME"

#doom emacs
target_subfolder="doom"
install_script="$target_subfolder/install.sh"
if [[ -f "$install_script" ]]; then
    echo "Executing $install_script in $target_subfolder"
    (cd "$target_subfolder" && chmod +x "./install.sh" && bash "./install.sh")
fi

#Enable docker (Docker Desktop)
#open -a Docker