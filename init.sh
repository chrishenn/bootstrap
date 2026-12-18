#!/bin/bash
set -e

function reset {
	sudo rm -rf /usr/local/share/mise
	mise cache clear
	mise implode --config -y
	rm -rf ~/.config/fnox
	rm -rf ~/.local/state/mise
	rm -rf ~/.config/mise
	rm -rf ~/.ssh
	sudo rm -f /etc/systemd/system/pangolin-site.service
}

function vars {
	if [ "$FNOX_AGE_KEY" = "" ]; then
		export FNOX_AGE_KEY=$(mise exec fnox -- fnox get FNOX_AGE_KEY)
		if [ "$FNOX_AGE_KEY" = "" ]; then
			echo "vars error: FNOX_AGE_KEY not set and fnox get failed"
			exit 1
		fi
	fighost
	if [ "$GITHUB_TOKEN" = "" ]; then
		export GITHUB_TOKEN=$(mise exec fnox -- fnox get GITHUB_TOKEN)
		if [ "$GITHUB_TOKEN" = "" ]; then
			echo "vars error: GITHUB_TOKEN not set and fnox get failed"
			exit 1
		fi
	fi
	echo "required vars set"
}

function main {
	if ! command -v mise >/dev/null; then
		curl -fsSL https://mise.run | sh
	fi

	vars
	# --config-dir requires this dir not exist
	rm -rf ~/.config/mise
	# required by dotfiles/.ssh key files - mode="fnox" needs fnox on PATH
	# we cannot do "mise use -g fnox" because that would create a mise config file under ~/.config/mise
	eval "$(~/.local/bin/mise activate bash)"

	# todo: secrets for sys files depend on fnox global secrets being loaded first by fnox config dotfile; hence two bootstrap runs here
	# status: moved fnox secret needed for pkg.pangolin.toml into local bootstrap fnox.toml file

	repo="https://github.com/chrishenn/bootstrap.git"
	dir="$HOME/Projects/bootstrap"
	cfg="home/.config/mise"

#	if [ "$MISE_ENV" = "" ]; then
#		mise bootstrap --from "$repo" --from-dir "$dir" --config-dir "$cfg" --skip-dirty --update -y --prompt-vars --force-dotfiles --only dotfiles
#	else
#		mise bootstrap --from "$repo" --from-dir "$dir" --config-dir "$cfg" --skip-dirty --update -y --prompt-vars --force-dotfiles --only dotfiles --save-env
#	fi
#	mise bootstrap --from "$repo" --from-dir "$dir" --skip-dirty --update -y

	args="--skip-dirty --update -y --prompt-vars --force-dotfiles"
	[[ "$MISE_ENV" != "" ]] && args+=" --save-env"
	mise exec fnox -- mise bootstrap --from "$repo" --from-dir "$dir" --config-dir "$cfg" $args
}

main
