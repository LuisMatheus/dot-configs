#!/bin/bash
set -euo pipefail

# Ensure the script is NOT run as root (Homebrew forbids running as root)
if [ "${EUID:-$(id -u)}" -eq 0 ]; then
  echo "Error: Homebrew and this script must not be run as root."
  exit 1
fi

HOME_DIR="$HOME"
CONFIG_HOME="$HOME_DIR/.config"
CUR_DIR="$(cd -- "$(dirname "$0")" >/dev/null 2>&1; pwd -P)"

# ==========================================
# 1. Argument Parsing & Default Flags
# ==========================================
RUN_UPDATE=true
INSTALL_DOCKER=true
INSTALL_K8S=true
INSTALL_DOOM=true
INSTALL_FONTS=true
INSTALL_OPENCODE=true
RUN_AUTOGIT=true

while [[ "$#" -gt 0 ]]; do
    case $1 in
        --skip-update) RUN_UPDATE=false ;;
        --skip-docker)
            INSTALL_DOCKER=false
            INSTALL_K8S=false # Minikube depends on Docker in this setup
            echo "Skipping Docker (and Minikube)..."
            ;;
        --skip-k8s) INSTALL_K8S=false ;;
        --skip-doom|--skip-emacs) INSTALL_DOOM=false ;;
        --skip-fonts) INSTALL_FONTS=false ;;
        --skip-opencode) INSTALL_OPENCODE=false ;;
        --skip-autogit) RUN_AUTOGIT=false ;;
        -h|--help)
            echo "Usage: $0 [options]"
            echo "Options:"
            echo "  --skip-update     Skip Homebrew update"
            echo "  --skip-docker     Skip Docker Desktop & Minikube"
            echo "  --skip-k8s        Skip Minikube setup"
            echo "  --skip-doom       Skip Doom Emacs setup"
            echo "  --skip-fonts      Skip BigBlue Terminal Nerd Font setup"
            echo "  --skip-opencode   Skip OpenCode installation"
            echo "  --skip-autogit    Skip autogit sub-script"
            exit 0
            ;;
        *) echo "Unknown parameter passed: $1"; exit 1 ;;
    esac
    shift
done

# ==========================================
# 2. Setup Homebrew
# ==========================================
if ! command -v brew &>/dev/null; then
    echo "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Ensure Homebrew environment is evaluated in current shell session
if [[ -f /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -f /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
fi

if [ "$RUN_UPDATE" = true ]; then
    echo "Updating Homebrew..."
    brew update
fi

# ==========================================
# 3. Dynamic Package Installation (Brew)
# ==========================================
FORMULAS=(
    gcc neovim node python3 unzip btop rust ripgrep
    fd fzf bat eza curl cmake lazygit git
)

CASKS=(
    alacritty
)

if [ "$INSTALL_DOOM" = true ]; then
    FORMULAS+=(emacs)
fi

if [ "$INSTALL_DOCKER" = true ]; then
    CASKS+=(docker)
fi

if [ "$INSTALL_K8S" = true ]; then
    FORMULAS+=(minikube)
fi

echo "Installing Homebrew formulas: ${FORMULAS[*]}"
brew install "${FORMULAS[@]}"

if [ ${#CASKS[@]} -gt 0 ]; then
    echo "Installing Homebrew casks: ${CASKS[*]}"
    brew install --cask "${CASKS[@]}"
fi

# ==========================================
# 4. Optional Configurations & CLI Tools
# ==========================================
if [ "$INSTALL_FONTS" = true ]; then
    echo "Checking BigBlue Terminal Nerd Font..."
    mkdir -p "$HOME_DIR/Library/Fonts"
    if ! ls "$HOME_DIR/Library/Fonts"/BigBlueTerm* >/dev/null 2>&1; then
        echo "Installing font to ~/Library/Fonts..."
        curl -fLo /tmp/BigBlueTerminal.zip https://github.com/ryanoasis/nerd-fonts/releases/latest/download/BigBlueTerminal.zip
        unzip -q -o /tmp/BigBlueTerminal.zip -d "$HOME_DIR/Library/Fonts"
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
fi

# ==========================================
# 5. Core Dotfiles & Symlinks
# ==========================================
echo "Initializing submodules and creating symlinks..."
git -C "$CUR_DIR" submodule update --init --recursive

mkdir -p "$CONFIG_HOME"
ln -sf "$CUR_DIR/.bashrc" "$HOME_DIR/.bashrc"
ln -sf "$CUR_DIR/.zshrc" "$HOME_DIR/.zshrc"
ln -sf "$CUR_DIR/doom" "$CONFIG_HOME/doom"

# ==========================================
# 6. Emacs Environment
# ==========================================
if [ "$INSTALL_DOOM" = true ]; then
    if [ ! -d "$CONFIG_HOME/emacs" ]; then
        echo "Installing Doom Emacs..."
        git clone --depth 1 https://github.com/doomemacs/doomemacs "$CONFIG_HOME/emacs"
        "$CONFIG_HOME/emacs/bin/doom" install --force
    else
        echo "Doom Emacs already cloned. Syncing..."
        "$CONFIG_HOME/emacs/bin/doom" sync
    fi
fi

# ==========================================
# 7. Services (Docker Desktop & Minikube)
# ==========================================
if [ "$INSTALL_DOCKER" = true ]; then
    echo "Checking Docker status..."
    if ! docker info >/dev/null 2>&1; then
        echo "Launching Docker Desktop..."
        open -a Docker

        echo "Waiting for Docker daemon to accept connections..."
        for _ in {1..30}; do
            docker info >/dev/null 2>&1 && break
            sleep 2
        done
    fi
fi

if [ "$INSTALL_K8S" = true ]; then
    echo "Checking Minikube status..."
    if ! minikube status >/dev/null 2>&1; then
        echo "Starting Minikube..."
        minikube start --driver=docker
        minikube addons enable ingress
        minikube addons enable metrics-server
    else
        echo "Minikube is already configured and running."
    fi
fi

echo "macOS setup script finished execution!"
