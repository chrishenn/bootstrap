#!/bin/bash

# rakuos manual setup steps

function installs {
	# todo: launching /usr/bin/bash in cosmic term did not set SHELL, needed for pixi installer to work
	export SHELL=/usr/bin/bash

	# mise, uv, pixi, proto, soar, brew
	curl https://mise.run | sh
	curl -LsSf https://astral.sh/uv/install.sh | sh
	curl -fsSL https://pixi.sh/install.sh | sh
	bash <(curl -fsSL https://titon.dev/install/proto.sh)
	curl -fsSL https://raw.githubusercontent.com/pkgforge/soar/main/install.sh | sh
	NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

	# mise bootstrap packages: tapped casks do not support lifecycle hooks on linux
	# rakuos ships with zed-editor?
	brew tap ublue-os/tap
	brew install --cask \
		jetbrains-toolbox-linux

	# rum invoked via dnf not supported on atomics by mise atm
	sudo rum install -y \
		input-remapper \
		kvantum \
		musl-devel \
		musl-gcc \
		musl-libc-static \
		nvidia-container-toolkit \
		docker-buildx-plugin \
		docker-ce \
		docker-ce-cli \
		docker-ce-rootless-extras \
		docker-compose-plugin \
		containerd.io
}

function mise_init {
	# export FNOX_AGE_KEY=
	export MISE_ENV=rakuos_set
	bash <(curl https://raw.githubusercontent.com/chrishenn/bootstrap/main/init.sh)
	soar apply -y
}
