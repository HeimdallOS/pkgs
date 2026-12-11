# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# containerd, its runc shim and ctr, linked statically.

FROM go AS build
ARG VERSION=v2.3.8
ARG SHA256=e57da2563c8cc40134cf0123c1acfa50eac33f564159baef1e0e3603f9280191
ARG URL=https://github.com/containerd/containerd/archive/refs/tags/${VERSION}.tar.gz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
make STATIC=1 VERSION="${VERSION}" REVISION=heimdallos BUILDTAGS="no_btrfs" bin/containerd bin/containerd-shim-runc-v2 bin/ctr
mkdir -p /out/usr/bin
install -m 0755 bin/containerd bin/containerd-shim-runc-v2 bin/ctr /out/usr/bin/
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh containerd "${VERSION}" Apache-2.0 "${URL}" "cpe:2.3:a:linuxfoundation:containerd:${VERSION#v}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
