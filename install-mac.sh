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
INSTALL_STARSHIP=false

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
    --emacs)        INSTALL_ALL=false; INSTALL_EMACS=true; shift ;;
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
  INSTALL_EMACS=true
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
    brew install fontconfig coreutils ansible terraform-ls markdown shellcheck pipenv pytest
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
  mkdir -p "$DOTFILES_DOOM/snippets"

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
  #if [[ ! -f "$HOME/.config/doom/early-init.el" ]]; then
    #info "Creating early-init.el native-compilation guard..."
    #cat << 'EOF_EARLY' > "$HOME/.config/doom/early-init.el"
#;; Prevent macOS clang deployment target mismatches during nativecomp
#(setq native-comp-jit-compilation nil)
#(setq startup-redirect-eln-cache nil)
#EOF_EARLY
  #fi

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

  # 9. LaunchAgent to auto-start the Emacs daemon at login
  info "Configuring Emacs daemon LaunchAgent..."

  LAUNCH_AGENTS_DIR="$HOME/Library/LaunchAgents"
  PLIST="$LAUNCH_AGENTS_DIR/com.matheus.emacs.daemon.plist"
  mkdir -p "$LAUNCH_AGENTS_DIR"

  # Locate GCC 16 libgccjit dir dynamically, fall back to known path
  GCC_JIT_PATH="$(find /opt/homebrew/Cellar/gcc/*/lib/gcc -type d -path '*aarch64-apple-darwin*/*' -name '16' 2>/dev/null | sort -V | tail -n 1)"
  if [[ -z "$GCC_JIT_PATH" || ! -d "$GCC_JIT_PATH" ]]; then
    GCC_JIT_PATH="/opt/homebrew/Cellar/gcc/16.2.0/lib/gcc/current/gcc/aarch64-apple-darwin27/16"
  fi

  cat > "$PLIST" << EOF_PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">

<plist version="1.0">
<dict>

    <key>Label</key>
    <string>com.matheus.emacs.daemon</string>

    <key>ProgramArguments</key>
    <array>
        <string>/Applications/Emacs.app/Contents/MacOS/bin/emacs</string>
        <string>--daemon</string>
    </array>

    <key>EnvironmentVariables</key>
    <dict>

        <!-- Homebrew -->
        <key>PATH</key>
        <string>/opt/homebrew/bin:/opt/homebrew/sbin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin</string>

        <!-- GCC 16 native compilation fix -->
        <key>LIBRARY_PATH</key>
        <string>${GCC_JIT_PATH}:/Applications/Emacs.app/Contents/Frameworks</string>

        <!-- Doom -->
        <key>DOOMDIR</key>
        <string>$HOME/.config/doom</string>

    </dict>

    <key>RunAtLoad</key>
    <true/>

    <key>KeepAlive</key>
    <false/>

    <key>ProcessType</key>
    <string>Background</string>

    <key>StandardOutPath</key>
    <string>/tmp/emacs-daemon.log</string>

    <key>StandardErrorPath</key>
    <string>/tmp/emacs-daemon-error.log</string>

</dict>
</plist>
EOF_PLIST

  # Idempotent reload: bootout if already loaded, then bootstrap + kickstart
  launchctl bootout "gui/$(id -u)/com.matheus.emacs.daemon" 2>/dev/null || true
  launchctl bootstrap "gui/$(id -u)" "$PLIST"
  launchctl kickstart "gui/$(id -u)/com.matheus.emacs.daemon" || true

  ok "Emacs daemon LaunchAgent installed and started."

fi

# ------------------------------------------------------------------------------
# Completion Message
# ------------------------------------------------------------------------------
ok "Installation and updates complete!"
info "Run 'source ~/.zshrc' or restart your terminal session to apply changes."
