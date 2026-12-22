#!/bin/bash
set -e

function reset {
	mise cache clear
	mise implode --config -y
	rm -rf ~/.config/fnox
	rm -rf ~/.local/state/mise
	rm -rf ~/.config/mise
	rm -rf ~/.ssh
	rm ~/.bashrc
	sudo rm -f /etc/systemd/system/pangolin-site.service
	. ~/.bashrc
}

function vars {
	if [ "$FNOX_AGE_KEY" = "" ]; then
		export FNOX_AGE_KEY=$(mise exec fnox -- fnox get FNOX_AGE_KEY)
		if [ "$FNOX_AGE_KEY" = "" ]; then
			echo "vars error: FNOX_AGE_KEY not set and fnox get failed"
			exit 1
		fi
	fi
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

	# mode="fnox" for dotfiles/.ssh key files needs fnox on PATH
	# we cannot do "mise use -g fnox" because that would create a mise config file under ~/.config/mise, which is not
	# 	allowed by --config-dir
	vars
	rm -rf ~/.config/mise
	eval "$(~/.local/bin/mise activate bash)"

	# todo: when mise bootstrap dotfiles attempts to write using fnox files write, fnox will not decrypt the age secrets, even though
	# FNOX_AGE_KEY is set, and this var SHOULD superseded the provider's key file, and even though the age key
	# file /var/home/chris/.ssh/id_ed25519 does not yet exist.
	# Fnox invoked from mise bootstrap simply will NOT decrypt the age-encrypted values in fnox/config.toml using FNOX_AGE_KEY
	# on the first mise bootstrap run no matter how I try to init fnox+mise in the ~current~ shell proc.

	repo="https://github.com/chrishenn/bootstrap.git"
	dir="$HOME/Projects/bootstrap"
	cfg="home/.config/mise"

	args="--skip-dirty --update -y --prompt-vars --force-dotfiles --only dotfiles"
	[[ "$MISE_ENV" != "" ]] && args+=" --save-env"
	mise bootstrap --from "$repo" --from-dir "$dir" --config-dir "$cfg" "$args"
	eval "$(fnox activate bash)"
	mise bootstrap --from "$repo" --from-dir "$dir" --skip-dirty --update -y

	#	if [ "$MISE_ENV" = "" ]; then
	#		mise bootstrap --from "$repo" --from-dir "$dir" --config-dir "$cfg" --skip-dirty --update -y --prompt-vars --force-dotfiles --only dotfiles
	#	else
	#		mise bootstrap --from "$repo" --from-dir "$dir" --config-dir "$cfg" --skip-dirty --update -y --prompt-vars --force-dotfiles --only dotfiles --save-env
	#	fi
	#	mise bootstrap --from "$repo" --from-dir "$dir" --skip-dirty --update -y
}

main
