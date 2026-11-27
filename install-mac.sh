#!/usr/bin/env bash
# ==============================================================================
# install-mac.sh - macOS Idempotent Setup Script (Neovim, OpenCode & Tooling)
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ------------------------------------------------------------------------------
# Flags and Defaults
# ------------------------------------------------------------------------------
INSTALL_ALL=true
INSTALL_NVIM=false
INSTALL_TOOLS=false
INSTALL_OPENCODE=false
INSTALL_FONTS=false
INSTALL_ALACRITTY=false
INSTALL_STARSHIP=false

# Docker & Kubernetes are strictly false by default
INSTALL_DOCKER=false
INSTALL_K8S=false

usage() {
  cat << EOF_USAGE
Usage: $(basename "$0") [FLAGS]

Flags:
  --all            Install standard configurations, tools, & OpenCode (default)
  --nvim           Install/Configure Neovim and LazyVim only
  --tools          Install core CLI tools (ripgrep, fd, eza, fzf, etc.)
  --opencode       Install OpenCode CLI
  --fonts          Install Nerd Fonts
  --alacritty      Install Alacritty terminal emulator
  --starship       Link Starship prompt config
  --docker         Install Docker Desktop & lazydocker (Opt-in, default: false)
  --kubernetes     Install Kubernetes tooling: kubectl, minikube, helm (Opt-in, default: false)
  -h, --help       Show this help message
EOF_USAGE
  exit 0
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --all)          INSTALL_ALL=true; shift ;;
    --nvim)         INSTALL_ALL=false; INSTALL_NVIM=true; shift ;;
    --tools)        INSTALL_ALL=false; INSTALL_TOOLS=true; shift ;;
    --opencode)     INSTALL_ALL=false; INSTALL_OPENCODE=true; shift ;;
    --fonts)        INSTALL_ALL=false; INSTALL_FONTS=true; shift ;;
    --alacritty)    INSTALL_ALL=false; INSTALL_ALACRITTY=true; shift ;;
    --starship)     INSTALL_ALL=false; INSTALL_STARSHIP=true; shift ;;
    --docker)       INSTALL_DOCKER=true; shift ;;
    --k8s|--kubernetes) INSTALL_K8S=true; shift ;;
    -h|--help)      usage ;;
    *)              echo "Unknown flag: $1"; usage ;;
  esac
done

if [[ "$INSTALL_ALL" == true ]]; then
  INSTALL_NVIM=true
  INSTALL_TOOLS=true
  INSTALL_OPENCODE=true
  INSTALL_FONTS=true
  INSTALL_ALACRITTY=true
  INSTALL_STARSHIP=true
fi

# ------------------------------------------------------------------------------
# Helpers & Logging
# ------------------------------------------------------------------------------
info()  { printf "\033[34m[INFO]\033[0m %s\n" "$1"; }
ok()    { printf "\033[32m[OK]\033[0m %s\n" "$1"; }
warn()  { printf "\033[33m[WARN]\033[0m %s\n" "$1"; }
error() { printf "\033[31m[ERROR]\033[0m %s\n" "$1"; }

# ------------------------------------------------------------------------------
# Prerequisites (Homebrew, Xcode CLI Tools, & Git Submodules)
# ------------------------------------------------------------------------------
info "Checking prerequisites..."

if ! command -v xcode-select &>/dev/null || ! xcode-select -p &>/dev/null; then
  info "Installing Xcode Command Line Tools..."
  xcode-select --install || true
fi

if ! command -v brew &>/dev/null; then
  info "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv 2>/dev/null || /usr/local/bin/brew shellenv 2>/dev/null)"
fi

# Sync and update repository Git submodules (Alacritty, etc.)
if [[ -d "$SCRIPT_DIR/.git" ]]; then
  info "Fetching and updating Git submodules..."
  git -C "$SCRIPT_DIR" submodule update --init --recursive
  ok "Git submodules up to date."
fi

# ------------------------------------------------------------------------------
# Core CLI Tools & Dependencies
# ------------------------------------------------------------------------------
if [[ "$INSTALL_TOOLS" == true ]]; then
  info "Installing core CLI tools via Homebrew..."
  
  FORMULAS=(
    git
    ripgrep
    fd
    fzf
    eza
    bat
    cmake
    starship
    neovim
    bash
  )

  for formula in "${FORMULAS[@]}"; do
    if brew list --formula "$formula" &>/dev/null; then
      ok "$formula is already installed."
    else
      info "Installing formula: $formula"
      brew install "$formula"
    fi
  done
fi

# ------------------------------------------------------------------------------
# OpenCode Setup
# ------------------------------------------------------------------------------
if [[ "$INSTALL_OPENCODE" == true ]]; then
  info "Setting up OpenCode..."
  
  if command -v opencode &>/dev/null; then
    ok "OpenCode is already installed."
  else
    info "Installing OpenCode..."
    if brew install opencode 2>/dev/null; then
      ok "OpenCode installed via Homebrew."
    elif command -v npm &>/dev/null; then
      info "Installing OpenCode via npm..."
      npm install -g opencode
      ok "OpenCode installed via npm."
    elif command -v pipx &>/dev/null; then
      info "Installing OpenCode via pipx..."
      pipx install opencode
      ok "OpenCode installed via pipx."
    else
      error "Could not install OpenCode automatically. Please install via Homebrew, npm, or pipx."
    fi
  fi
fi

# ------------------------------------------------------------------------------
# Fonts Setup
# ------------------------------------------------------------------------------
if [[ "$INSTALL_FONTS" == true ]]; then
  info "Configuring Nerd Fonts..."
  
  mkdir -p "$HOME/Library/Fonts"

  if brew list --cask font-symbols-only-nerd-font &>/dev/null && brew list --cask font-departure-mono-nerd-font &>/dev/null; then
    ok "Nerd Fonts (DepartureMono & Symbols) already installed."
  else
    info "Installing DepartureMono Nerd Font and Symbols-Only Nerd Font..."
    brew install --cask font-symbols-only-nerd-font font-departure-mono-nerd-font || true
  fi
fi

# ------------------------------------------------------------------------------
# Alacritty Setup
# ------------------------------------------------------------------------------
if [[ "$INSTALL_ALACRITTY" == true ]]; then
  info "Setting up Alacritty terminal..."
  if brew list --cask alacritty &>/dev/null || [[ -d "/Applications/Alacritty.app" ]]; then
    ok "Alacritty is already installed."
  else
    info "Installing Alacritty via Homebrew Cask..."
    brew install --cask alacritty
  fi

  DOTFILES_ALACRITTY="$SCRIPT_DIR/alacritty"
  mkdir -p "$DOTFILES_ALACRITTY"

  info "Linking dotfiles Alacritty config ($DOTFILES_ALACRITTY -> ~/.config/alacritty)..."
  if [[ -d "$HOME/.config/alacritty" && ! -L "$HOME/.config/alacritty" ]]; then
    if [[ -z "$(ls -A "$HOME/.config/alacritty")" ]]; then
      rm -rf "$HOME/.config/alacritty"
    else
      mv "$HOME/.config/alacritty" "$HOME/.config/alacritty.backup.$(date +%s)"
    fi
  fi
  ln -sfn "$DOTFILES_ALACRITTY" "$HOME/.config/alacritty"
fi

# ------------------------------------------------------------------------------
# Starship Setup
# ------------------------------------------------------------------------------
if [[ "$INSTALL_STARSHIP" == true ]]; then
  DOTFILES_STARSHIP="$SCRIPT_DIR/starship"

  if [[ -f "$DOTFILES_STARSHIP/starship.toml" ]]; then
    info "Linking dotfiles Starship config ($DOTFILES_STARSHIP/starship.toml -> ~/.config/starship.toml)..."
    if [[ -f "$HOME/.config/starship.toml" && ! -L "$HOME/.config/starship.toml" ]]; then
      mv "$HOME/.config/starship.toml" "$HOME/.config/starship.toml.backup.$(date +%s)"
    fi
    ln -sfn "$DOTFILES_STARSHIP/starship.toml" "$HOME/.config/starship.toml"
  fi
fi

# ------------------------------------------------------------------------------
# Docker Setup (Opt-in)
# ------------------------------------------------------------------------------
if [[ "$INSTALL_DOCKER" == true ]]; then
  info "Setting up Docker Desktop..."
  if brew list --cask docker &>/dev/null || [[ -d "/Applications/Docker.app" ]]; then
    ok "Docker Desktop is already installed."
  else
    info "Installing Docker Desktop via Homebrew Cask..."
    brew install --cask docker
  fi

  info "Setting up lazydocker..."
  if brew list --formula lazydocker &>/dev/null; then
    ok "lazydocker is already installed."
  else
    info "Installing lazydocker via Homebrew..."
    brew install jesseduffield/lazydocker/lazydocker
  fi
fi

# ------------------------------------------------------------------------------
# Kubernetes Setup (Opt-in)
# ------------------------------------------------------------------------------
if [[ "$INSTALL_K8S" == true ]]; then
  info "Setting up Kubernetes tools..."
  
  K8S_FORMULAS=(
    kubectl
    minikube
    helm
  )

  for formula in "${K8S_FORMULAS[@]}"; do
    if brew list --formula "$formula" &>/dev/null; then
      ok "$formula is already installed."
    else
      info "Installing formula: $formula"
      brew install "$formula"
    fi
  done
fi

# ------------------------------------------------------------------------------
# Neovim Setup
# ------------------------------------------------------------------------------
if [[ "$INSTALL_NVIM" == true ]]; then
  if ! brew list --formula neovim &>/dev/null; then
    brew install neovim
  fi
  mkdir -p "$HOME/.config"
  if [[ -e "$HOME/.config/nvim" && ! -L "$HOME/.config/nvim" ]]; then
    mv "$HOME/.config/nvim" "$HOME/.config/nvim.backup.$(date +%s)"
  fi
  ln -sfn "$SCRIPT_DIR/nvim" "$HOME/.config/nvim"
  nvim --headless '+Lazy! install' +qa
fi

# ------------------------------------------------------------------------------
# Completion Message
# ------------------------------------------------------------------------------
ok "Installation and updates complete!"
info "Run 'source ~/.zshrc' or restart your terminal session to apply changes."
