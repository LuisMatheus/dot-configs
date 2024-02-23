#!/bin/bash

#setup lazygit
sudo dnf copr enable atim/lazygit -y

#setup docker
sudo dnf -y install dnf-plugins-core
sudo dnf config-manager --add-repo https://download.docker.com/linux/fedora/docker-ce.repo

#install dependencies
sudo dnf install -y gcc zsh neovim npm nodejs python3-pip unzip cifs-utils btop cargo rust ripgrep fd-find java-1.8.0-openjdk java-11-openjdk java-17-openjdk eza curl cmake docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin lazygit

#Nerd fonts
sudo mkdir /usr/share/fonts/3270
curl --create-dirs -OL --output-dir /tmp/font https://github.com/ryanoasis/nerd-fonts/releases/download/v3.1.1/3270.zip
unzip /tmp/font/3270.zip -d /tmp/font
sudo mv /tmp/font/*.ttf /usr/share/fonts/3270
sudo fc-cache -fv

#Links
#ZSH
HOME_DIR=/home/$USER
ln .zshrc "$HOME_DIR"

export XDG_CONFIG_HOME="$HOME"/.config

mkdir -p "$XDG_CONFIG_HOME"/nvim
ln -sf "$PWD/nvim" "$XDG_CONFIG_HOME"/nvim

sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM"/plugins/zsh-syntax-highlighting
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"/themes/powerlevel10k

#Enable docker
#sudo systemctl enable docker --now
