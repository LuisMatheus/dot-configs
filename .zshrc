# ---- History ----
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000

setopt SHARE_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_FIND_NO_DUPS
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS

# ---- Options ----
setopt AUTO_CD
setopt INTERACTIVE_COMMENTS
setopt NO_BEEP

# ---- Environment & Deployment Target ----
export MACOSX_DEPLOYMENT_TARGET="15.0"

typeset -U path PATH
export PATH="/Applications/Emacs.app/Contents/MacOS/bin:/Applications/Emacs.app/Contents/MacOS:$PATH"
export PATH="$HOME/.config/emacs/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.opencode/bin:$PATH"

# ---- Completion ----
autoload -Uz compinit
compinit

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-prompt ''
zstyle ':completion:*' group-name ''

# ---- Aliases ----
alias '~'="$HOME"

# Navigation & Utilities
alias c="clear"
alias sedit=sudoedit
alias t="eza -RTX --icons --level=2 --git-ignore --git"
alias ls='eza --icons'
alias ll='eza -lah --icons'
alias la='eza -a --icons'
alias lt='eza --tree --level=2 --icons'

# Search & File Picker (fzf / bat / fd)
alias fzf="fzf --layout reverse --info inline --preview 'bat -n --color=always {}' --preview-window right,60,border-horizontal --bind 'enter:become(nvim {})'"
alias vif="fd --type f --hidden --absolute-path --exclude 'node_modules/*' --exclude 'venv/*' --exclude 'target/*' --exclude 'bin/*' --exclude '*.log' --exclude '__pycache__' --exclude 'dist/*' --exclude 'build/*' --exclude 'out/*' | fzf --layout reverse --info inline --preview 'bat -n --color=always {}' --preview-window right,60,border-horizontal --bind 'enter:become(nvim {})'"
alias cat='bat'

# Python Virtual Environments
alias venvc="python3 -m venv venv"
alias venva="source ./venv/bin/activate"
alias venvd="deactivate"

# Containers & Kubernetes
alias kubectl="minikube kubectl --"
alias dockers="docker ps -aq | xargs docker stop | xargs docker rm"

# ---- Emacs GUI Environment & Shortcuts ----
export EDITOR="emacsclient -nc -a ''"
export VISUAL="emacsclient -nc -a ''"

e() {                                        # Open GUI window fullscreen on a new Space
    emacsclient -nc -a "" "$@" && \
    emacsclient -e '(toggle-frame-fullscreen)' >/dev/null
}
alias et='emacsclient -nw -a ""'            # Open inside terminal
alias ekill='emacsclient -e "(kill-emacs)"' # Stop running Emacs daemon

# ---- Syntax Highlighting (must stay last) ----
[[ -r /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && \
  source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Fix Emacs Plus native compilation: GCC libemutls_w.a
_gcc_bin="$(ls "$(brew --prefix gcc)/bin"/gcc-* 2>/dev/null | grep -E 'gcc-[0-9]+$' | sort -V | tail -1)"
if [ -n "$_gcc_bin" ]; then
  _gcc_lib="$(dirname "$("$_gcc_bin" -print-file-name=libemutls_w.a)")"
  export LIBRARY_PATH="$_gcc_lib:/Applications/Emacs.app/Contents/Frameworks${LIBRARY_PATH:+:$LIBRARY_PATH}"
fi
unset _gcc_bin _gcc_lib

eval "$(starship init zsh)"
