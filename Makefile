PKG_ID    := $(shell yq e ".id" manifest.yaml)
PKG_VERSION := $(shell yq e ".version" manifest.yaml)

# Delete the target of a rule if its recipe exits with a non-zero status.
.DELETE_ON_ERROR:

all: verify

verify: $(PKG_ID).s9pk
	@start-sdk verify s9pk $(PKG_ID).s9pk
	@echo ""
	@echo "Done! Package ready: $(PKG_ID).s9pk"
	@echo "Filesize: $$(du -h $(PKG_ID).s9pk | cut -f1)"

# Install directly to a running StartOS instance (requires ~/.embassy/config.yaml)
install:
ifeq (,$(wildcard ~/.embassy/config.yaml))
	@echo ""
	@echo 'You must define "host: http://server-name.local" in ~/.embassy/config.yaml first'
	@echo ""
else
	start-cli package install $(PKG_ID).s9pk
endif

clean:
	rm -rf docker-images
	rm -f $(PKG_ID).s9pk

# Build for arm64 only (most Start9 devices are Raspberry Pi / arm64)
arm:
	@rm -f docker-images/x86_64.tar
	ARCH=aarch64 $(MAKE)

# Build for x86_64 only
x86:
	@rm -f docker-images/aarch64.tar
	ARCH=x86_64 $(MAKE)

# -------------------------------------------------------
# Docker image build targets
# -------------------------------------------------------

docker-images/aarch64.tar: Dockerfile docker_entrypoint.sh check-web.sh
ifeq ($(ARCH),x86_64)
	# Skip arm64 build when targeting x86_64 only
else
	mkdir -p docker-images
	docker buildx build \
		--tag start9/$(PKG_ID)/main:$(PKG_VERSION) \
		--platform linux/arm64 \
		-o type=docker,dest=docker-images/aarch64.tar \
		.
endif

docker-images/x86_64.tar: Dockerfile docker_entrypoint.sh check-web.sh
ifeq ($(ARCH),aarch64)
	# Skip x86_64 build when targeting arm64 only
else
	mkdir -p docker-images
	docker buildx build \
		--tag start9/$(PKG_ID)/main:$(PKG_VERSION) \
		--platform linux/amd64 \
		-o type=docker,dest=docker-images/x86_64.tar \
		.
endif

# -------------------------------------------------------
# Package target
# -------------------------------------------------------

$(PKG_ID).s9pk: manifest.yaml instructions.md LICENSE icon.png \
                docker-images/aarch64.tar docker-images/x86_64.tar
ifeq ($(ARCH),aarch64)
	@echo "start-sdk: Building aarch64-only package..."
else ifeq ($(ARCH),x86_64)
	@echo "start-sdk: Building x86_64-only package..."
else
	@echo "start-sdk: Building universal package (arm64 + amd64)..."
endif
	start-sdk pack

.PHONY: all verify install clean arm x86
