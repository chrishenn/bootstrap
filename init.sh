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
	if [ "$OP_SERVICE_ACCOUNT_TOKEN" = "" ]; then
		# case: you're logged into op cli using account login
		export OP_SERVICE_ACCOUNT_TOKEN=$(mise exec op -- op read op://homelab/svc/credential)
		if [ "$OP_SERVICE_ACCOUNT_TOKEN" = "" ]; then
			echo "vars error: OP_SERVICE_ACCOUNT_TOKEN not set and op read failed"
			exit 1
		fi
	fi
	if [ "$GITHUB_TOKEN" = "" ]; then
		export GITHUB_TOKEN=$(mise exec op -- op read op://homelab/github/credential)
		if [ "$GITHUB_TOKEN" = "" ]; then
			echo "vars error: GITHUB_TOKEN not set and op read failed"
			exit 1
		fi
	fi
	echo "required vars set"
}

function main {
	if ! command -v mise >/dev/null; then
		curl -fsSL https://mise.run | sh
	fi

	# todo: if I remove this, one of the bootstrap calls errs with "need fnox on path" - not sure what that's about
	eval "$(~/.local/bin/mise activate bash)"
	vars
	# --config-dir requires this removed
	rm -rf ~/.config/mise

	# todo: secrets for sys files depend on fnox global secrets being loaded first by dotfiles; hence two bootstrap runs here
	repo="https://github.com/chrishenn/bootstrap.git"
	dir="$HOME/Projects/bootstrap"
	cfg="home/.config/mise"
	if [ "$MISE_ENV" = "" ]; then
		mise exec op fnox -- mise bootstrap --from "$repo" --from-dir "$dir" --config-dir "$cfg" --skip-dirty --update -y --prompt-vars --force-dotfiles --only dotfiles
	else
		mise exec op fnox -- mise bootstrap --from "$repo" --from-dir "$dir" --config-dir "$cfg" --skip-dirty --update -y --prompt-vars --force-dotfiles --only dotfiles --save-env
	fi
	# todo: I don't know how to force fnox to load secrets from config, so have to use `fnox exec` here
	mise exec op fnox -- fnox exec -- mise bootstrap --from "$repo" --from-dir "$dir" --skip-dirty --update -y
}

main
