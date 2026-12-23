# If not running interactively, don't do anything
case $- in
	*i*) ;;
	*) return;;
esac

# blesh
#[[ $- == *i* ]] && source -- "$HOME/.local/share/blesh/ble.sh" --attach=none

# don't put duplicate lines or lines starting with space in the history.
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=1000
HISTFILESIZE=2000

# check the window size after each command and, if necessary, update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will match all files and zero or more directories and
# subdirectories.
shopt -s globstar

# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
	debian_chroot=$(cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
	xterm-color|*-256color) color_prompt=yes;;
esac
force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
	if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
	# We have color support; assume it's compliant with Ecma-48
	# (ISO/IEC-6429). (Lack of such support is extremely rare, and such
	# a case would tend to support setf rather than setaf.)
	color_prompt=yes
	else
	color_prompt=
	fi
fi

if [ "$color_prompt" = yes ]; then
	PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
else
	PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
fi
unset color_prompt force_color_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm*|rxvt*)
	PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
	;;
*)
	;;
esac

# enable color support of ls
if [ -x /usr/bin/dircolors ]; then
	test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
fi

# colored GCC warnings and errors
export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# Add an "alert" alias for long running commands. Use like so: `sleep 10; alert`
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

if [ -f ~/.bash_aliases ]; then
	. ~/.bash_aliases
fi

# enable programmable completion features (you don't need to enable this, if it's already enabled in /etc/bash.bashrc
# and /etc/profile sources /etc/bash.bashrc).
if ! shopt -oq posix; then
	if [ -f /usr/share/bash-completion/bash_completion ]; then
		. /usr/share/bash-completion/bash_completion
	elif [ -f /etc/bash_completion ]; then
		. /etc/bash_completion
	fi
fi

#### user helpers
_exist_cmd() { command -v "$1" >/dev/null 2>&1; }
_exist_file() { test -f "$1" >/dev/null 2>&1; }
_exist_dir() { test -d "$1" >/dev/null 2>&1; }
_path_append() { [[ ":$PATH:" != *":$1:"* ]] && export PATH="$PATH:$1"; }
_path_prepend() { [[ ":$PATH:" != *":$1:"* ]] && export PATH="$1:$PATH"; }
_path_remove() { export PATH=$(echo ":$PATH:" | tr ':' '\n' | grep -v "^$1$" | paste -sd ':' - | sed 's/^://;s/:$//'); }
_path_print() { echo "$PATH" | tr ':' '\n'; }

#### user settings
# export SHELL=/usr/bin/bash
# export GTK_MENU_BAR_ACCEL=""
# export SYSTEMD_PAGER=cat
# unset SSH_ASKPASS
# unset SSH_ASKPASS_REQUIRE

_exist_dir "$HOME/.local/bin" && _path_append "$HOME/.local/bin"
_exist_dir "$HOME/.pixi/bin" && _path_append "$HOME/.pixi/bin"
_exist_dir "$HOME/.local/share/JetBrains/Toolbox/scripts" && _path_append "$HOME/.local/share/JetBrains/Toolbox/scripts"
_exist_dir "$HOME/.local/share/soar/bin" && _path_append "$HOME/.local/share/soar/bin"

if _exist_dir "$HOME/.proto"; then
	export PROTO_HOME="$HOME/.proto"
	_path_append "$PROTO_HOME/shims"
	_path_append "$PROTO_HOME/bin"
fi

_exist_file "/home/linuxbrew/.linuxbrew/bin/brew" && eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
_exist_file "$HOME/.xmake/profile" && source "$HOME/.xmake/profile"
_exist_file "$HOME/.cargo/env" && source "$HOME/.cargo/env"

if _exist_file "$HOME/.local/share/pnpm"; then
	export PNPM_HOME="$HOME/.local/share/pnpm"
	_path_append "$PNPM_HOME"
fi

# ordering matters here: mise followed by bins that are installed by mise
_exist_cmd mise && eval "$(mise activate bash)"
_exist_cmd zoxide && eval "$(zoxide init bash)"
_exist_cmd starship && eval "$(starship init bash)"
_exist_cmd fnox && eval "$(fnox activate bash)"
_exist_cmd op && source <(op completion bash)

# not installed by mise
_exist_cmd pixi && eval "$(pixi completion --shell bash)"
