#!/bin/bash

# rakuos manual setup steps

function installs {
	# mise, uv, pixi, proto, soar, brew
	curl https://mise.run | sh
	curl -LsSf https://astral.sh/uv/install.sh | sh
	curl -fsSL https://pixi.sh/install.sh | sh
	bash <(curl -fsSL https://titon.dev/install/proto.sh)
	curl -fsSL https://raw.githubusercontent.com/pkgforge/soar/main/install.sh | sh
	/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

	# mise bootstrap packages: tapped casks do not support lifecycle hooks on linux
	brew tap ublue-os/tap
	brew install --cask \
		jetbrains-toolbox-linux
}

function mise_init {
	# export FNOX_AGE_KEY=
	export MISE_ENV=rakuos_set
	bash <(curl https://raw.githubusercontent.com/chrishenn/bootstrap/main/init.sh)
	soar apply -y
}
