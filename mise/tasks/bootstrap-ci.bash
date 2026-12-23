#!/usr/bin/env bash

# shellcheck source=mise/lib/base.bash
source "$(dirname "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")")/lib/base.bash"
trap 'exit_handler "$?" "${0##*/}"' EXIT

function main {
	local -r project_root="${1:-$MISE_PROJECT_ROOT}"
	if ! command -v mise &>/dev/null; then
		install_mise
	else
		update_mise
	fi
	install_mise_plugins

	# Keep the build in the shell where mise was located or installed.
	if [[ "${2:-}" == ci ]]; then
		mise run build
	fi
}

function install_mise {
	info "Installing mise"
	curl https://mise.run | sh
	export PATH="${HOME}/.local/bin:${PATH}"
	mise trust --yes "${project_root}"
}

function update_mise {
	info "Updating mise"
	mise self-update --yes || true # Ignore errors if mise is already up-to-date
}

function install_mise_plugins {
	info "Installing mise plugins"
	mise plugins update
	mise install --yes
	mise upgrade
	mise reshim
}

main "$@"
