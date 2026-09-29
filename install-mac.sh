#!/usr/bin/env bash
# ==============================================================================
# install-mac.sh - macOS Idempotent Setup Script (Doom Emacs, OpenCode & Tooling)
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ------------------------------------------------------------------------------
# Flags and Defaults
# ------------------------------------------------------------------------------
INSTALL_ALL=true
INSTALL_EMACS=false
INSTALL_TOOLS=false
INSTALL_OPENCODE=false
INSTALL_FONTS=false
INSTALL_ALACRITTY=false

# Docker & Kubernetes are strictly false by default
INSTALL_DOCKER=false
INSTALL_K8S=false

usage() {
  cat << EOF_USAGE
Usage: $(basename "$0") [FLAGS]

Flags:
  --all            Install standard configurations, tools, & OpenCode (default)
  --emacs          Install/Configure GUI Emacs & Doom Emacs only
  --tools          Install core CLI tools (ripgrep, fd, eza, fzf, etc.)
  --opencode       Install OpenCode CLI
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
    --opencode)     INSTALL_ALL=false; INSTALL_OPENCODE=true; shift ;;
    --fonts)        INSTALL_ALL=false; INSTALL_FONTS=true; shift ;;
    --alacritty)    INSTALL_ALL=false; INSTALL_ALACRITTY=true; shift ;;
    --docker)       INSTALL_DOCKER=true; shift ;;
    --k8s|--kubernetes) INSTALL_K8S=true; shift ;;
    -h|--help)      usage ;;
    *)              echo "Unknown flag: $1"; usage ;;
  esac
done

if [[ "$INSTALL_ALL" == true ]]; then
  INSTALL_EMACS=true
  INSTALL_TOOLS=true
  INSTALL_OPENCODE=true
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

# Sync and update repository Git submodules (Doom, Alacritty, etc.)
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

  # 3. Export Emacs.app PATH and deployment target in script subshell scope
  export PATH="/Applications/Emacs.app/Contents/MacOS/bin:/Applications/Emacs.app/Contents/MacOS:$PATH"
  export MACOSX_DEPLOYMENT_TARGET="15.0"

  # 4. Clone Doom Emacs core repository
  mkdir -p "$HOME/.config"
  rm -f "$HOME/.emacs" "$HOME/.emacs.el"
  
  if [[ ! -d "$HOME/.config/emacs" ]]; then
    info "Cloning Doom Emacs core repository into ~/.config/emacs..."
    git clone --depth 1 https://github.com/doomemacs/doomemacs "$HOME/.config/emacs"
  else
    ok "Doom Emacs core repo present in ~/.config/emacs."
  fi

  # Link ~/.emacs.d -> ~/.config/emacs
  ln -sfn "$HOME/.config/emacs" "$HOME/.emacs.d"

  # 5. Symlink repository dotfiles doom folder ($SCRIPT_DIR/doom -> ~/.config/doom)
  DOTFILES_DOOM="$SCRIPT_DIR/doom"
  mkdir -p "$DOTFILES_DOOM"

  info "Linking dotfiles Doom config ($DOTFILES_DOOM -> ~/.config/doom)..."
  if [[ -d "$HOME/.config/doom" && ! -L "$HOME/.config/doom" ]]; then
    if [[ -z "$(ls -A "$HOME/.config/doom")" ]]; then
      rm -rf "$HOME/.config/doom"
    else
      mv "$HOME/.config/doom" "$HOME/.config/doom.backup.$(date +%s)"
    fi
  fi
  ln -sfn "$DOTFILES_DOOM" "$HOME/.config/doom"

  # 6. Safety guard for native-compilation on newer macOS builds
  if [[ ! -f "$HOME/.config/doom/early-init.el" ]]; then
    info "Creating early-init.el native-compilation guard..."
    cat << 'EOF_EARLY' > "$HOME/.config/doom/early-init.el"
;; Prevent macOS clang deployment target mismatches during nativecomp
(setq native-comp-jit-compilation nil)
(setq startup-redirect-eln-cache nil)
EOF_EARLY
  fi

  # 7. Clear native compilation cache
  rm -rf "$HOME/.emacs.d/eln-cache" "$HOME/.config/emacs/.local/cache/eln-cache"

  # 8. Non-interactive Doom Emacs installation / sync
  if [[ ! -f "$HOME/.config/emacs/bin/doom" ]]; then
    warn "Doom Emacs binary not found at ~/.config/emacs/bin/doom."
  else
    info "Installing / Syncing Doom Emacs..."
    if [[ ! -d "$HOME/.local/share/doom" && ! -d "$HOME/.config/emacs/.local/etc" ]]; then
      "$HOME/.config/emacs/bin/doom" install --yes --force
    else
      "$HOME/.config/emacs/bin/doom" sync --env
    fi
  fi

  # 9. Update ~/.zshrc configuration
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
