# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# The toolchain with Go from go.dev, for the packages written in Go.

FROM toolchain AS go
ARG TARGETARCH
ARG VERSION=1.27.5
ARG SHA256_AMD64=174b28eaedab04ef98bf14ee72d24122d14f66fcde618c76028b61d9f88fff91
ARG SHA256_ARM64=6646f0fca41f88090aef3ebbfc2b93a80b33c329f16f8a140302809eea0ebbdb
RUN --mount=type=bind,from=hack,target=/hack <<EOT
set -eu
case "${TARGETARCH}" in
  amd64) sum="${SHA256_AMD64}" ;;
  arm64) sum="${SHA256_ARM64}" ;;
  *) echo "go: no pinned checksum for ${TARGETARCH}" >&2; exit 1 ;;
esac
/hack/fetch.sh "https://go.dev/dl/go${VERSION}.linux-${TARGETARCH}.tar.gz" "${sum}" /tmp/go.tar.gz
tar -xzf /tmp/go.tar.gz -C /usr/local
rm /tmp/go.tar.gz
EOT
ENV PATH=/usr/local/go/bin:${PATH} \
    GOTOOLCHAIN=local \
    GOFLAGS=-trimpath \
    GOCACHE=/root/.cache/go-build \
    GOMODCACHE=/root/go/pkg/mod
