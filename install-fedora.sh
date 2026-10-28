#!/bin/bash
set -euo pipefail

# Ensure the script is NOT run as root
if [ "$EUID" -eq 0 ]; then
	echo "Error: Do not run this script as root. Run as your standard user (sudo is used internally)."
	exit 1
fi

HOME_DIR="/home/$USER"
CONFIG_HOME="$HOME_DIR/.config"
CUR_DIR="$(
	cd -- "$(dirname "$0")" >/dev/null 2>&1
	pwd -P
)"

# ==========================================
# 1. Argument Parsing & Default Flags
# ==========================================
RUN_UPDATE=true
INSTALL_DOCKER=true
INSTALL_K8S=true
INSTALL_DOOM=true
INSTALL_BLE=true
INSTALL_FONTS=true
RUN_AUTOGIT=true
INSTALL_TERRAFORM=true
INSTALL_OPENCODE=true

while [[ "$#" -gt 0 ]]; do
	case $1 in
	--skip-update) RUN_UPDATE=false ;;
	--skip-docker)
		INSTALL_DOCKER=false
		INSTALL_K8S=false # Minikube depends on Docker in this setup
		echo "Skipping Docker (and Minikube)..."
		;;
	--skip-k8s) INSTALL_K8S=false ;;
	--skip-doom | --skip-emacs) INSTALL_DOOM=false ;;
	--skip-ble) INSTALL_BLE=false ;;
	--skip-fonts) INSTALL_FONTS=false ;;
	--skip-autogit) RUN_AUTOGIT=false ;;
	--skip-terraform) INSTALL_TERRAFORM=false ;;
	--skip-opencode) INSTALL_OPENCODE=false ;;
	-h | --help)
		echo "Usage: $0 [options]"
		echo "Options:"
		echo "  --skip-update     Skip full system DNF update"
		echo "  --skip-docker     Skip Docker installation (also skips k8s)"
		echo "  --skip-k8s        Skip Minikube/Kubernetes setup"
		echo "  --skip-doom       Skip Doom Emacs setup"
		echo "  --skip-ble        Skip ble.sh setup"
		echo "  --skip-fonts      Skip BigBlue Terminal Nerd Font setup"
		echo "  --skip-autogit    Skip autogit sub-script"
		echo "  --skip-terraform  Skip Terraform language server setup"
		echo "  --skip-opencode   Skip OpenCode installation"
		exit 0
		;;
	*)
		echo "Unknown parameter passed: $1"
		exit 1
		;;
	esac
	shift
done

# ==========================================
# 2. System Updates & Repositories
# ==========================================
if [ "$RUN_UPDATE" = true ]; then
	echo "Running system update..."
	sudo dnf update -y
fi

# Always enable lazygit repo as it is a core dependency
sudo dnf copr enable atim/lazygit -y

if [ "$INSTALL_DOCKER" = true ]; then
	sudo curl -o /etc/yum.repos.d/docker-ce.repo https://download.docker.com/linux/fedora/docker-ce.repo
fi

if [ "$INSTALL_TERRAFORM" = true ]; then
	sudo curl -o /etc/yum.repos.d/hashicorp.repo https://rpm.releases.hashicorp.com/fedora/hashicorp.repo
fi

# ==========================================
# 3. Dynamic Package Installation
# ==========================================
# Base packages that will always be installed
PACKAGES=(
	gcc neovim python3-pip unzip cifs-utils btop cargo rust ripgrep
	fd-find fzf bat libtool eza curl cmake lazygit
)

if [ "$INSTALL_DOOM" = true ]; then
	# Added dependencies for Doom Emacs tools modules
	PACKAGES+=(emacs ansible markdown python3-pytest shfmt ShellCheck)
fi

if [ "$INSTALL_DOCKER" = true ]; then
	PACKAGES+=(dnf-plugins-core docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin)
fi

if [ "$INSTALL_K8S" = true ]; then
	PACKAGES+=(minikube)
fi

if [ "$INSTALL_TERRAFORM" = true ]; then
	# Added base terraform package next to the LS
	PACKAGES+=(terraform terraform-ls)
fi

echo "Installing packages: ${PACKAGES[*]}"
sudo dnf install -y "${PACKAGES[@]}"

# ==========================================
# 4. Optional Configurations & CLI Tools
# ==========================================
if [ "$INSTALL_FONTS" = true ]; then
	echo "Checking BigBlue Terminal Nerd Font..."
	mkdir -p "$HOME_DIR/.local/share/fonts"
	if ! ls "$HOME_DIR/.local/share/fonts"/BigBlueTerm* >/dev/null 2>&1; then
		echo "Installing font..."
		curl -fLo /tmp/BigBlueTerminal.zip https://github.com/ryanoasis/nerd-fonts/releases/latest/download/BigBlueTerminal.zip
		unzip -q -o /tmp/BigBlueTerminal.zip -d "$HOME_DIR/.local/share/fonts"
		fc-cache -fv
		rm /tmp/BigBlueTerminal.zip
	else
		echo "BigBlue Terminal Nerd Font already installed."
	fi
fi

if [ "$INSTALL_OPENCODE" = true ]; then
	echo "Checking OpenCode..."
	if ! command -v opencode >/dev/null 2>&1 && [ ! -f "$HOME_DIR/.local/bin/opencode" ]; then
		echo "Installing OpenCode..."
		curl -fsSL https://opencode.ai/install.sh | bash
	else
		echo "OpenCode is already installed."
	fi
fi

if [ "$RUN_AUTOGIT" = true ]; then
	target_subfolder="autogit"
	install_script="$target_subfolder/install.sh"
	if [[ -f "$install_script" ]]; then
		echo "Executing $install_script in $target_subfolder"
		(cd "$target_subfolder" && chmod +x "./install.sh" && bash "./install.sh")
	fi
fi

# ==========================================
# 5. Core Dotfiles (Always Run)
# ==========================================
echo "Initializing submodules and creating symlinks..."
git -C "$CUR_DIR" submodule update --init --recursive
ln -sfvr .bashrc "$HOME_DIR/"
ln -sfvr ./doom "$CONFIG_HOME/"

# ==========================================
# 6. Emacs & Shell Environments
# ==========================================
if [ "$INSTALL_DOOM" = true ]; then
	echo "Installing external linters and formatters for Doom..."
	# Python tools
	pip3 install --user black pipenv

	# dockfmt
	mkdir -p "$HOME_DIR/.local/bin"
	if [ ! -f "$HOME_DIR/.local/bin/dockfmt" ]; then
		echo "Downloading dockfmt..."
		curl -sL https://github.com/jessfraz/dockfmt/releases/latest/download/dockfmt-linux-amd64 -o "$HOME_DIR/.local/bin/dockfmt"
		chmod +x "$HOME_DIR/.local/bin/dockfmt"
	fi

	if [ ! -d "$CONFIG_HOME/emacs" ]; then
		echo "Installing Doom Emacs..."
		git clone --depth 1 https://github.com/doomemacs/doomemacs "$CONFIG_HOME/emacs"
		"$CONFIG_HOME/emacs/bin/doom" install --force
	else
		echo "Doom Emacs already cloned. Syncing..."
		"$CONFIG_HOME/emacs/bin/doom" sync
	fi
fi

if [ "$INSTALL_BLE" = true ]; then
	# Check if ble.sh is already installed in ~/.local/share/ble.sh
	if [ ! -f "$HOME_DIR/.local/share/ble.sh/ble.sh" ]; then
		echo "Installing ble.sh into ~/.local..."
		# Create a temporary directory in /tmp
		BLE_BUILD_DIR=$(mktemp -d -t blesh-build-XXXXXX)

		# Clone, build, and cleanup automatically
		git clone --recursive --depth 1 --shallow-submodules https://github.com/akinomyoga/ble.sh.git "$BLE_BUILD_DIR"
		make -C "$BLE_BUILD_DIR" install PREFIX="$HOME_DIR/.local"
	else
		echo "ble.sh is already installed."
	fi
fi

# ==========================================
# 7. Services (Docker & Minikube)
# ==========================================
if [ "$INSTALL_DOCKER" = true ]; then
	echo "Configuring Docker..."
	sudo systemctl enable docker --now
	sudo usermod -aG docker "$USER"

	# wait for the docker daemon socket to accept connections
	for _ in {1..30}; do
		sudo docker info >/dev/null 2>&1 && break
		sleep 1
	done

	echo "Checking lazydocker..."
	if ! command -v lazydocker >/dev/null 2>&1 && [ ! -f "$HOME_DIR/.local/bin/lazydocker" ]; then
		echo "Installing lazydocker..."
		case "$(uname -m)" in
		x86_64) LZD_ARCH="x86_64" ;;
		aarch64 | arm64) LZD_ARCH="arm64" ;;
		*)
			echo "Unsupported architecture for lazydocker: $(uname -m)"
			exit 1
			;;
		esac

		LZD_VERSION="$(curl -fsSL https://api.github.com/repos/jesseduffield/lazydocker/releases/latest | grep -oP '"tag_name": "\K[^"]+')"
		LZD_TMP_DIR="$(mktemp -d -t lazydocker-XXXXXX)"
		curl -fLo "$LZD_TMP_DIR/lazydocker.tar.gz" \
			"https://github.com/jesseduffield/lazydocker/releases/download/${LZD_VERSION}/lazydocker_${LZD_VERSION#v}_Linux_${LZD_ARCH}.tar.gz"
		tar -xzf "$LZD_TMP_DIR/lazydocker.tar.gz" -C "$LZD_TMP_DIR" lazydocker
		mkdir -p "$HOME_DIR/.local/bin"
		install -m 0755 "$LZD_TMP_DIR/lazydocker" "$HOME_DIR/.local/bin/lazydocker"
		rm -rf "$LZD_TMP_DIR"
		echo "lazydocker installed to $HOME_DIR/.local/bin/lazydocker"
	else
		echo "lazydocker is already installed."
	fi
fi

if [ "$INSTALL_K8S" = true ]; then
	echo "Checking Minikube status..."
	# Idempotency: Only start Minikube if it isn't already running
	if ! minikube status >/dev/null 2>&1; then
		echo "Starting Minikube..."
		sg docker -c "
            minikube start --driver=docker && \
            minikube addons enable ingress && \
            minikube addons enable metrics-server
        "
	else
		echo "Minikube is already configured and running."
	fi
fi

echo "Setup script finished execution!"
