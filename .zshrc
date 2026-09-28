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

# ---- Environment ----
export PATH="$HOME/.local/bin:$PATH"
export EDITOR='emacs'
export VISUAL='emacs'
export PATH="$HOME/.config/emacs/bin:$PATH"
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

alias fzf="fzf  --layout reverse --info inline --preview 'bat -n --color=always {}' --preview-window right,60,border-horizontal --bind 'enter:become(nvim {})'"
alias vif="fd --type f --hidden --absolute-path --exclude 'node_modules/*' --exclude 'venv/*' --exclude 'target/*' --exclude 'bin/*' --exclude '*.log' --exclude '__pycache__' --exclude 'dist/*' --exclude 'build/*' --exclude 'out/*'  | fzf  --layout reverse --info inline --preview 'bat -n --color=always {}' --preview-window right,60,border-horizontal --bind 'enter:become(nvim {})'"
alias sedit=sudoedit
alias kubectl="minikube kubectl --"
alias venvc="python3 -m venv venv"
alias venva="source ./venv/bin/activate"
alias venvd="deactivate"
alias t="eza -RTX --icons --level=2 --git-ignore --git"
alias dockers="docker ps -aq | xargs docker stop | xargs docker rm"
alias c="clear"

alias e='emacsclient -nc -a ""'
alias et='emacsclient -nw -a ""'
alias ekill='emacsclient -e "(kill-emacs)"'

# ---- Syntax highlighting (must stay last) ----
[[ -r /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] &&
  source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
