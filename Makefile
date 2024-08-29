.DEFAULT_GOAL := help

PATH_TO_BROKER := ../radicle-ci-broker

# Detect docker or podman being available, with preference to podman.
DOCKER := $(shell command -v podman >/dev/null 2>&1 && echo podman || echo docker)
COMPOSE := bin/docker-compose

ARCH := `uname -m | sed -e 's/arm64/aarch64/'`
PLATFORM := `uname -s | tr '[:upper:]' '[:lower:]'`

VARIANT ?= apple-darwin
ifeq ($(shell uname -s), Linux)
    VARIANT=unknown-linux-musl
endif

BROKER_VERSION := v0.5.0

RUST_TOOLCHAIN := `cat $(PATH_TO_BROKER)/rust-toolchain | head 1`


.PHONY: images
image: ## Build container image.
	echo "building images for $(ARCH)..."
	$(DOCKER) build \
	 --build-arg PLATFORM=$(ARCH)-$(VARIANT) \
	 --build-arg BROKER_VERSION=$(BROKER_VERSION) \
	 --build-arg RUST_TOOLCHAIN=$(RUST_TOOLCHAIN) \
	 --file radicle-ci-broker/Containerfile \
	 --tag radicle_in_containers/radicle-broker:dev \
	 $(PATH_TO_BROKER)

.PHONY: smoke
smoke: ## Smoke test for container image
	$(DOCKER) run -it radicle_in_containers/radicle-broker:dev --version | grep 'CI broker starts'


# Check http://marmelab.com/blog/2016/02/29/auto-documented-makefile.html
help: ## Print this help
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST) | sort
