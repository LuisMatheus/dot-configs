#!/usr/bin/env bash
# ==============================================================================
# install-mac.sh - macOS Idempotent Setup Script (Doom Emacs & Tooling)
# ==============================================================================
set -euo pipefail

# ------------------------------------------------------------------------------
# Flags and Defaults
# ------------------------------------------------------------------------------
INSTALL_ALL=true
INSTALL_EMACS=false
INSTALL_TOOLS=false
INSTALL_FONTS=false
INSTALL_ALACRITTY=false

# Docker & Kubernetes are strictly false by default
INSTALL_DOCKER=false
INSTALL_K8S=false

usage() {
  cat << EOF_USAGE
Usage: $(basename "$0") [FLAGS]

Flags:
  --all            Install standard configurations & tools (default)
  --emacs          Install/Configure GUI Emacs & Doom Emacs only
  --tools          Install core CLI tools (ripgrep, fd, eza, fzf, etc.)
  --fonts          Install Nerd Fonts
  --alacritty      Install Alacritty terminal emulator
  --docker         Install Docker Desktop (Opt-in, default: false)
  --kubernetes     Install Kubernetes tooling: kubectl, minikube, helm (Opt-in, default: false)
  -h, --help       Show this help message
EOF_USAGE
  exit 0
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --all)          INSTALL_ALL=true; shift ;;
    --emacs)        INSTALL_ALL=false; INSTALL_EMACS=true; shift ;;
    --tools)        INSTALL_ALL=false; INSTALL_TOOLS=true; shift ;;
    --fonts)        INSTALL_ALL=false; INSTALL_FONTS=true; shift ;;
    --alacritty)    INSTALL_ALL=false; INSTALL_ALACRITTY=true; shift ;;
    --docker)       INSTALL_DOCKER=true; shift ;;
    --k8s|--kubernetes) INSTALL_K8S=true; shift ;;
    -h|--help)      usage ;;
    *)              echo "Unknown flag: $1"; usage ;;
  esac
done

# Standard --all behavior (Docker & Kubernetes remain opt-in unless explicitly flagged)
if [[ "$INSTALL_ALL" == true ]]; then
  INSTALL_EMACS=true
  INSTALL_TOOLS=true
  INSTALL_FONTS=true
  INSTALL_ALACRITTY=true
fi

# ------------------------------------------------------------------------------
# Helpers & Logging
# ------------------------------------------------------------------------------
info()  { printf "\033[34m[INFO]\033[0m %s\n" "$1"; }
ok()    { printf "\033[32m[OK]\033[0m %s\n" "$1"; }
warn()  { printf "\033[33m[WARN]\033[0m %s\n" "$1"; }
error() { printf "\033[31m[ERROR]\033[0m %s\n" "$1"; }

# ------------------------------------------------------------------------------
# Prerequisites (Homebrew & Xcode CLI Tools)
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
    neovim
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
# Fonts Setup
# ------------------------------------------------------------------------------
if [[ "$INSTALL_FONTS" == true ]]; then
  info "Configuring Nerd Fonts..."
  
  mkdir -p "$HOME/Library/Fonts"

  if brew list --cask font-symbols-only-nerd-font &>/dev/null || brew list --cask font-bigblue-terminal-nerd-font &>/dev/null; then
    ok "Nerd Fonts already installed."
  else
    brew install --cask font-symbols-only-nerd-font font-bigblue-terminal-nerd-font || true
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
# GUI Emacs & Doom Emacs Setup
# ------------------------------------------------------------------------------
if [[ "$INSTALL_EMACS" == true ]]; then
  info "Setting up GUI Emacs and Doom Emacs..."

  # 1. Ensure CLI-only formula is uninstalled to prevent binary conflicts
  if brew list --formula emacs &>/dev/null; then
    warn "Uninstalling CLI-only Emacs formula to prevent conflict with GUI App..."
    brew uninstall --force emacs
  fi

  # 2. Install GUI Emacs Cask
  if [[ -d "/Applications/Emacs.app" ]]; then
    ok "GUI Emacs.app is already installed."
  else
    info "Installing Emacs GUI app via Homebrew Cask..."
    brew install --cask emacs
  fi

  # 3. Export Emacs.app PATH immediately in the script environment
  export PATH="/Applications/Emacs.app/Contents/MacOS/bin:/Applications/Emacs.app/Contents/MacOS:$PATH"
  export MACOSX_DEPLOYMENT_TARGET="15.0"

  # 4. Clean legacy init/config files and symlink ~/.config/emacs to ~/.emacs.d
  info "Configuring Emacs directory structure..."
  rm -f "$HOME/.emacs" "$HOME/.emacs.el"
  mkdir -p "$HOME/.config"
  
  if [[ ! -d "$HOME/.config/emacs" ]]; then
    info "Cloning Doom Emacs repository..."
    git clone --depth 1 https://github.com/doomemacs/doomemacs "$HOME/.config/emacs"
  else
    ok "Doom Emacs repo already present in ~/.config/emacs."
  fi

  # Maintain ~/.emacs.d symlink so macOS Emacs.app finds the config unconditionally
  ln -sfn "$HOME/.config/emacs" "$HOME/.emacs.d"

  # 5. Configure ~/.config/doom early-init safety guards (disables JIT compilation errors)
  mkdir -p "$HOME/.config/doom"
  if [[ ! -f "$HOME/.config/doom/early-init.el" ]]; then
    info "Creating early-init.el native-compilation guard..."
    cat << 'EOF_EARLY' > "$HOME/.config/doom/early-init.el"
;; Prevent macOS clang deployment target mismatches during nativecomp
(setq native-comp-jit-compilation nil)
(setq startup-redirect-eln-cache nil)
EOF_EARLY
  fi

  # 6. Clear stale native compilation caches
  rm -rf "$HOME/.emacs.d/eln-cache" "$HOME/.config/emacs/.local/cache/eln-cache"

  # 7. Run Doom Installer non-interactively
  if [[ ! -f "$HOME/.config/emacs/bin/doom" ]]; then
    warn "Doom Emacs binary not found at ~/.config/emacs/bin/doom."
  else
    info "Installing / Syncing Doom Emacs..."
    "$HOME/.config/emacs/bin/doom" install --no-config --no-env --no-fonts --force || true
    "$HOME/.config/emacs/bin/doom" sync --env
  fi

  # 8. Configure Environment and Shell Exports in ~/.zshrc
  info "Updating ~/.zshrc configuration..."

  ZSHRC="$HOME/.zshrc"
  touch "$ZSHRC"

  if ! grep -q 'MACOSX_DEPLOYMENT_TARGET="15.0"' "$ZSHRC"; then
    echo 'export MACOSX_DEPLOYMENT_TARGET="15.0"' >> "$ZSHRC"
  fi

  EMACS_APP_PATH='/Applications/Emacs.app/Contents/MacOS/bin:/Applications/Emacs.app/Contents/MacOS'
  if ! grep -q "$EMACS_APP_PATH" "$ZSHRC"; then
    echo "export PATH=\"$EMACS_APP_PATH:\$PATH\"" >> "$ZSHRC"
  fi

  if ! grep -q '$HOME/.config/emacs/bin' "$ZSHRC"; then
    echo 'export PATH="$HOME/.config/emacs/bin:$PATH"' >> "$ZSHRC"
  fi

  if ! grep -q "alias e=" "$ZSHRC"; then
    cat << 'EOF_ZSH' >> "$ZSHRC"

# ---- Emacs GUI Environment & Shortcuts ----
export EDITOR="emacsclient -nc -a ''"
export VISUAL="emacsclient -nc -a ''"

alias e='emacsclient -nc -a ""'             # Open GUI window (auto-starts daemon if off)
alias et='emacsclient -nw -a ""'            # Open inside terminal
alias ekill='emacsclient -e "(kill-emacs)"' # Stop running Emacs daemon
EOF_ZSH
  fi
fi

# ------------------------------------------------------------------------------
# Completion Message
# ------------------------------------------------------------------------------
ok "Installation and updates complete!"
info "Run 'source ~/.zshrc' or restart your terminal session to apply changes."
