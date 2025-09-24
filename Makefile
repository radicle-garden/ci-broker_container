.DEFAULT_GOAL := help

PATH_TO_BROKER := ./ci-broker

CONCOURSE_ADAPTER_VERSION := v0.6.2
GITHUB_ACTIONS_ADAPTER_VERSION := v0.6.2
WEBHOOKS_ADAPTER_VERSION := v0.6.2
ZULIP_ADAPTER_VERSION := v0.5.1

# Detect docker or podman being available, with preference to podman.
DOCKER := $(shell command -v podman >/dev/null 2>&1 && echo podman || echo docker)
COMPOSE := bin/docker-compose

ARCH := `uname -m | sed -e 's/arm64/aarch64/'`

VARIANT ?= apple-darwin
ifeq ($(shell uname -s), Linux)
    VARIANT=unknown-linux-musl
endif

RUST_TOOLCHAIN := `awk -F'"' '/rust-version/ {print $$2}' $(PATH_TO_BROKER)/Cargo.toml`


.PHONY: images
image: ## Build container image.
	echo "building images for $(ARCH)..."
	$(DOCKER) build \
	 --build-arg PLATFORM=$(ARCH)-$(VARIANT) \
	 --build-arg RUST_TOOLCHAIN=$(RUST_TOOLCHAIN) \
	 --build-arg CONCOURSE_ADAPTER_VERSION=$(CONCOURSE_ADAPTER_VERSION) \
	 --build-arg GITHUB_ACTIONS_ADAPTER_VERSION=$(GITHUB_ACTIONS_ADAPTER_VERSION) \
	 --build-arg WEBHOOKS_ADAPTER_VERSION=$(WEBHOOKS_ADAPTER_VERSION) \
	 --build-arg ZULIP_ADAPTER_VERSION=$(ZULIP_ADAPTER_VERSION) \
	 --file radicle-ci-broker/Containerfile \
	 --tag radicle_in_containers/radicle-broker:dev \
	 $(PATH_TO_BROKER)

.PHONY: smoke
smoke: ## Smoke test for container image
	$(DOCKER) run -it radicle_in_containers/radicle-broker:dev --version | grep 'CI broker starts'

.PHONY: update
fetch:
	cd ci-broker
	git fetch origin 'refs/namespaces/z6MkgEMYod7Hxfy9qCvDv5hYHkZ4ciWmLFgfvm3Wn1b2w2FV/refs/tags/*:refs/tags/*'
	cd ../

# Check http://marmelab.com/blog/2016/02/29/auto-documented-makefile.html
help: ## Print this help
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST) | sort
