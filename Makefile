.DEFAULT_GOAL := build
VERSION ?= 0.2.0
ADDON := ideonlab_connect
FILES := config.yaml build.yaml Dockerfile run.sh README.md DOCS.md CHANGELOG.md icon.png logo.png
OUTPUT := dist/repository
.PHONY: build local prepare-release agent image-amd64 image-aarch64 local-image-amd64 local-image-aarch64

build:
	mkdir -p $(OUTPUT)/$(ADDON)
	cp repository.yaml README.md $(OUTPUT)/
	cp $(addprefix $(ADDON)/,$(FILES)) $(OUTPUT)/$(ADDON)/
	cp -R $(ADDON)/checksums $(OUTPUT)/$(ADDON)/
	rm -f $(OUTPUT)/$(ADDON)/ideonlab-agent-amd64 $(OUTPUT)/$(ADDON)/ideonlab-agent-aarch64

local: build
	cp Dockerfile.local $(OUTPUT)/$(ADDON)/Dockerfile
	cp ../go/agent/dist/linux-amd64/ideonlab-agent $(OUTPUT)/$(ADDON)/ideonlab-agent-amd64
	cp ../go/agent/dist/linux-arm64/ideonlab-agent $(OUTPUT)/$(ADDON)/ideonlab-agent-aarch64

agent:
	$(MAKE) -C ../go/agent build

prepare-release:
	python3 scripts/prepare_release.py

image-amd64: build
	docker build --platform linux/amd64 --build-arg BUILD_FROM=ghcr.io/home-assistant/amd64-base:3.21 --build-arg BUILD_ARCH=amd64 -t ideonlab-ha:$(VERSION)-amd64 $(OUTPUT)/$(ADDON)

image-aarch64: build
	docker build --platform linux/arm64 --build-arg BUILD_FROM=ghcr.io/home-assistant/aarch64-base:3.21 --build-arg BUILD_ARCH=aarch64 -t ideonlab-ha:$(VERSION)-aarch64 $(OUTPUT)/$(ADDON)

local-image-amd64: local
	docker build --platform linux/amd64 --build-arg BUILD_FROM=ghcr.io/home-assistant/amd64-base:3.21 --build-arg BUILD_ARCH=amd64 -t ideonlab-ha:$(VERSION)-amd64-local $(OUTPUT)/$(ADDON)

local-image-aarch64: local
	docker build --platform linux/arm64 --build-arg BUILD_FROM=ghcr.io/home-assistant/aarch64-base:3.21 --build-arg BUILD_ARCH=aarch64 -t ideonlab-ha:$(VERSION)-aarch64-local $(OUTPUT)/$(ADDON)
