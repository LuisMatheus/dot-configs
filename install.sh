#!/bin/bash

sudo dnf update -y

#setup lazygit
sudo dnf copr enable atim/lazygit -y

#setup swaync
dnf copr enable erikreider/SwayNotificationCenter -y

#setup docker
sudo dnf -y install dnf-plugins-core
sudo dnf config-manager --add-repo https://download.docker.com/linux/fedora/docker-ce.repo

#install dependencies
sudo dnf install -y gcc zsh neovim npm nodejs python3-pip unzip cifs-utils btop cargo rust ripgrep fd-find \
	java-1.8.0-openjdk java-11-openjdk java-17-openjdk eza curl cmake docker-ce docker-ce-cli containerd.io \
	docker-buildx-plugin docker-compose-plugin lazygit hyprland waybar wlogout alacritty grim slurp swappy \
	wl-clipboard SwayNotificationCenter hyprpaper


HOME_DIR=/home/$USER
CONFIG_HOME="$HOME"/.config
ZSH_CUSTOM="$HOME"/.oh-my-zsh/custom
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
else

sed -i "s|cfg=.*|cfg=nvim $CUR_DIR|" ./zshrc

#Links
ln -sfvr .zshrc "$HOME_DIR"
ln -sfvr ./nvim "$CONFIG_HOME"
ln -sfvr ./hypr "$CONFIG_HOME"
ln -sfvr ./waybar "$CONFIG_HOME"
ln -sfvr ./wofi "$CONFIG_HOME"
ln -sfvr ./swaync "$CONFIG_HOME"
ln -sfvr ./alacritty "$CONFIG_HOME"
ln -sfvr ./swappy "$CONFIG_HOME"
ln -sfvr ./wallpaper "$CONFIG_HOME"


#Daily wallpaper
target_subfolder="wallpaper"
install_script="$target_subfolder/install.sh"
if [[ -f "$install_script" ]]; then
    echo "Executing $install_script in $target_subfolder"
    (cd "$target_subfolder" && chmod +x "./install.sh" && bash "./install.sh")
else

#Enable docker
#sudo systemctl enable docker --now

mkdir -p "$ZSH_CUSTOM"
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM"/plugins/zsh-syntax-highlighting
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"/themes/powerlevel10k
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
p10k configure

