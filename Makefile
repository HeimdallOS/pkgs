# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# make                  build every package for PLATFORM
# make <package>        build one package and the packages it needs
# make smoke            assemble the packages and check that they run
# make push             build every package and push it to REGISTRY
#
# Builds run in BuildKit. Run them on a CI runner or a build pod, not on a
# laptop: the full set compiles for about an hour on four cores.

REGISTRY ?= ghcr.io/heimdallos/pkgs
TAG ?= $(shell git describe --tags --always --dirty)
PLATFORM ?= linux/amd64

BAKE = REGISTRY=$(REGISTRY) TAG=$(TAG) docker buildx bake --set '*.platform=$(PLATFORM)'
PACKAGES := $(notdir $(filter-out packages/toolchain packages/go,$(wildcard packages/*)))

.PHONY: all push smoke order $(PACKAGES)

all:
	$(BAKE) default

push:
	$(BAKE) --push default

smoke:
	$(BAKE) smoke

order:
	@hack/build-order.sh

$(PACKAGES):
	$(BAKE) $@
