.PHONY: all up bootstrap-ci down teardown ci build
.SILENT:  # all targets silent

project_root = $(realpath $(dir $(abspath $(lastword $(MAKEFILE_LIST)))))

all: ci

up: bootstrap-ci
bootstrap-ci:
	"$(project_root)/mise/tasks/bootstrap-ci.bash" "$(project_root)"

ci: bootstrap-ci
ci build:
	PATH="$$PATH:$$HOME/.local/bin" mise run build

down: teardown
teardown:
	$(project_root)/mise/tasks/teardown.bash
