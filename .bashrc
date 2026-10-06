# ---- Distro bootstrap ----
# Source global definitions
if [ -f /etc/bashrc ]; then
	. /etc/bashrc
fi

# User specific aliases and functions
if [ -d ~/.bashrc.d ]; then
	for rc in ~/.bashrc.d/*; do
		if [ -f "$rc" ]; then
			. "$rc"
		fi
	done
fi
unset rc

# ---- History ----
HISTFILE="$HOME/.bash_history"
HISTSIZE=50000
HISTFILESIZE=50000

HISTCONTROL=ignoreboth:erasedups
shopt -s histappend
shopt -s cmdhist

# ---- Options ----
shopt -s checkwinsize
shopt -s autocd
set -o interactive-comments
bind 'set bell-style none'

# ---- Environment & PATH ----
export PATH="$HOME/.config/emacs/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.opencode/bin:$PATH"

# ---- Completion ----
shopt -s progcomp
if [ -f /usr/share/bash-completion/bash_completion ]; then
	. /usr/share/bash-completion/bash_completion
elif [ -f /etc/bash_completion ]; then
	. /etc/bash_completion
fi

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

alias e='emacsclient -nc -a ""'
alias et='emacsclient -nw -a ""'            # Open inside terminal
alias ekill='emacsclient -e "(kill-emacs)"' # Stop running Emacs daemon

# ---- ble.sh (must stay last) ----
if [[ $- == *i* ]] && [[ -r ~/.local/share/blesh/ble.sh ]]; then
	source -- ~/.local/share/blesh/ble.sh
fi
