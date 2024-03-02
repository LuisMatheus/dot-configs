#!/bin/bash

sudo dnf update -y

#setup lazygit
sudo dnf copr enable atim/lazygit -y

#setup docker
sudo dnf -y install dnf-plugins-core
sudo dnf config-manager --add-repo https://download.docker.com/linux/fedora/docker-ce.repo

#install dependencies
sudo dnf install -y gcc zsh neovim npm nodejs python3-pip unzip cifs-utils btop cargo rust ripgrep fd-find java-1.8.0-openjdk java-11-openjdk java-17-openjdk eza curl cmake docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin lazygit

HOME_DIR=/home/$USER
CONFIG_HOME="$HOME"/.config
CUR_DIR=$(dirname "$0")
ZSH_CUSTOM="$HOME"/.oh-my-zsh/custom

#setup timer and autogit
sudo chmod +x "$CUR_DIR/autogit/autogit.sh"
sudo sed -i "s|ExecStart=.*|ExecStart=/bin/bash $CUR_DIR/autogit/autogit.sh|" "$CUR_DIR/autogit/autogit.service"
sudo sed -i "s|User=.*|User=$USER|" "$CUR_DIR/autogit/autogit.service"

sudo cp "$CUR_DIR/autogit/autogit.service" "/etc/systemd/system/"
sudo cp "$CUR_DIR/autogit/autogit.timer" "/etc/systemd/system/"
sudo ln -s /etc/systemd/system/autogit.service /etc/systemd/system/multi-user.target.wants/autogit.service
sudo ln -s /etc/systemd/system/autogit.timer /etc/systemd/system/timers.target.wants/autogit.timer

sudo systemctl daemon-reload
sudo systemctl enable autogit.service --now
sudo systemctl enable autogit.timer --now

#Links
ln -sfvr .zshrc "$HOME_DIR"/.zshrc
ln -sfvr ./nvim "$CONFIG_HOME"

#Nerd fonts
sudo mkdir /usr/share/fonts/terminus
curl --create-dirs -OL --output-dir /tmp/font https://github.com/ryanoasis/nerd-fonts/releases/download/v3.1.1/Terminus.zip
unzip /tmp/font/Terminus.zip -d /tmp/font
sudo mv /tmp/font/*.ttf /usr/share/fonts/terminus
sudo fc-cache -fv

mkdir -p "$ZSH_CUSTOM"
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM"/plugins/zsh-syntax-highlighting
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"/themes/powerlevel10k
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
p10k configure

#Enable docker
#sudo systemctl enable docker --now
