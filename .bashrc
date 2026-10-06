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

alias cat='bat'

# ---- fzf / fd / bat / Emacs ----
# fd is the file source for fzf (fast, respects .gitignore, skips junk)
_FD_OPTS="--hidden --follow --strip-cwd-prefix --exclude .git --exclude node_modules --exclude venv --exclude .venv --exclude target --exclude __pycache__ --exclude dist --exclude build --exclude out --exclude '*.log'"
export FZF_DEFAULT_COMMAND="fd --type f $_FD_OPTS"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fd --type d $_FD_OPTS"

# Preview: directories as a tree, files with syntax highlighting (first 300 lines)
_FZF_PREVIEW='if [ -d {} ]; then eza --tree --level=2 --icons --color=always {}; else bat -n --color=always --line-range=:300 {}; fi'

# Global look & keys. Tab = multi-select, Ctrl-/ = toggle preview
export FZF_DEFAULT_OPTS="--layout=reverse --info=inline --height=80% --border --multi \
--preview-window=right,60%,border-left \
--bind='ctrl-/:toggle-preview,ctrl-d:preview-half-page-down,ctrl-u:preview-half-page-up'"

# Ctrl-T (paste file), Alt-C (cd), Ctrl-R (history) get context-specific options
export FZF_CTRL_T_OPTS="--preview '$_FZF_PREVIEW'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --icons --color=always {}'"
export FZF_CTRL_R_OPTS="--no-multi --preview 'echo {}' --preview-window=down,3,wrap"

# Shell integration (Ctrl-T / Ctrl-R / Alt-C / ** completion)
if command -v fzf >/dev/null 2>&1; then
	eval "$(fzf --bash 2>/dev/null)"
fi

# vif [query]  - fuzzy-find files and open them in Emacs (Tab selects several)
vif() {
	local files
	mapfile -t files < <(eval "$FZF_DEFAULT_COMMAND" | fzf --query "$*" --preview "$_FZF_PREVIEW")
	((${#files[@]})) && emacsclient -n -r -a "" "${files[@]}"
}

# vift [query] - same, but open inside the terminal (emacsclient -nw)
vift() {
	local files
	mapfile -t files < <(eval "$FZF_DEFAULT_COMMAND" | fzf --query "$*" --preview "$_FZF_PREVIEW")
	((${#files[@]})) && emacsclient -nw -a "" "${files[@]}"
}

# vig [query] [dir] - live content search: ripgrep runs inside fzf and re-runs
# as you type. Enter opens the match in Emacs at that line. Needs `rg`.
#   vig                 start empty, type to search the current directory
#   vig brew            start with "brew" already typed
#   vig brew ~/proj     search a specific directory
vig() {
	local dir sel file line rg_cmd
	dir=$(printf '%q' "${2:-.}")
	rg_cmd="rg --line-number --column --no-heading --color=always --smart-case --hidden --glob '!.git' -- "
	sel=$(
		fzf --ansi --disabled --no-multi --query "$1" --delimiter : \
			--prompt 'rg> ' \
			--bind "start:reload:test -n {q} && $rg_cmd {q} $dir || true" \
			--bind "change:reload:sleep 0.1; test -n {q} && $rg_cmd {q} $dir || true" \
			--preview 'bat -n --color=always --highlight-line {2} {1}' \
			--preview-window 'right,60%,+{2}+3/3,~3'
	) || return
	IFS=: read -r file line _ <<<"$sel"
	emacsclient -n -r -a "" "+$line" "$file"
}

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
    ble-face command_function=fg=blue
fi
