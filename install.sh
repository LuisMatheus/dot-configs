#!/bin/bash

sudo dnf update -y

#setup lazygit
sudo dnf copr enable atim/lazygit -y

#setup docker
sudo dnf -y install dnf-plugins-core
sudo dnf config-manager --add-repo https://download.docker.com/linux/fedora/docker-ce.repo

#setup hashicorp (terraform-ls); DNF5 replaced config-manager --add-repo, so fetch the repo file directly
sudo curl -o /etc/yum.repos.d/hashicorp.repo https://rpm.releases.hashicorp.com/fedora/hashicorp.repo

#install dependencies
sudo dnf install -y gcc emacs neovim npm nodejs python3-pip unzip cifs-utils btop cargo rust ripgrep fd-find fzf bat libtool \
	eza curl cmake minikube docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin lazygit terraform-ls

#install language servers (Docker, YAML)
sudo npm install -g dockerfile-language-server-nodejs yaml-language-server

#TODO adicionar fontes

HOME_DIR=/home/$USER
CONFIG_HOME="$HOME"/.config
CUR_DIR="$(
	cd -- "$(dirname "$0")" >/dev/null 2>&1
	pwd -P
)"

#autogit
target_subfolder="autogit"
install_script="$target_subfolder/install.sh"
if [[ -f "$install_script" ]]; then
    echo "Executing $install_script in $target_subfolder"
    (cd "$target_subfolder" && chmod +x "./install.sh" && bash "./install.sh")
fi

#Init submodules (clone the doom config)
git -C "$CUR_DIR" submodule update --init --recursive

#Links
ln -sfvr .bashrc "$HOME_DIR"
ln -sfvr ./doom "$CONFIG_HOME"

#doom emacs
git clone --depth 1 https://github.com/doomemacs/doomemacs "$CONFIG_HOME/emacs"
bash "$CONFIG_HOME/emacs/bin/doom" install > /dev/null 2>&1 &

#ble.sh (syntax highlight, auto complete)
git clone --recursive --depth 1 --shallow-submodules https://github.com/akinomyoga/ble.sh.git
make -C ble.sh install PREFIX=~/.local

#Enable docker (required by the minikube docker driver below)
sudo systemctl enable docker --now

#wait for the docker daemon socket to accept connections
for _ in {1..30}; do sudo docker info >/dev/null 2>&1 && break; sleep 1; done

#setup minikube (docker driver; bundles its own kubectl)
minikube start --driver=docker
minikube addons enable ingress
minikube addons enable metrics-server

source ~/.bashrc
