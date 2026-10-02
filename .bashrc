# .bashrc
# Path to your oh-my-zsh installation.
export PATH="$HOME/.local/bin:$PATH"
export EDITOR='emacs'
export VISUAL='emacs'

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
export PATH="$HOME/.config/emacs/bin:$PATH"

# Source global definitions
if [ -f /etc/bashrc ]; then
	. /etc/bashrc
fi

# User specific environment
if ! [[ "$PATH" =~ "$HOME/.local/bin:$HOME/bin:" ]]; then
	PATH="$HOME/.local/bin:$HOME/bin:$PATH"
fi
export PATH

# Uncomment the following line if you don't like systemctl's auto-paging feature:
# export SYSTEMD_PAGER=

# User specific aliases and functions
if [ -d ~/.bashrc.d ]; then
	for rc in ~/.bashrc.d/*; do
		if [ -f "$rc" ]; then
			. "$rc"
		fi
	done
fi
unset rc

# opencode
export PATH=/home/matheus/.opencode/bin:$PATH

# ble.sh
[[ $- == *i* ]] && [[ -r ~/.ble.sh/ble.sh ]] && source ~/.ble.sh/ble.sh
source -- ~/.local/share/blesh/ble.sh
source -- ~/.local/share/blesh/ble.sh
