# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# The reference CNI plugins, built without cgo.

FROM go AS build
ARG VERSION=v1.10.0
ARG SHA256=15a36f0a88e90704126d2d523a9704c4cab2439a4a19c9ac23961b31c2a311c6
ARG URL=https://github.com/containernetworking/plugins/archive/refs/tags/${VERSION}.tar.gz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
export CGO_ENABLED=0
mkdir -p /out/opt/cni/bin
for d in plugins/main/* plugins/ipam/* plugins/meta/*; do
  [ -d "$d" ] || continue
  name="$(basename "$d")"
  case "$name" in windows) continue ;; esac
  go build -ldflags "-s -w -X github.com/containernetworking/plugins/pkg/utils/buildversion.BuildVersion=${VERSION}" -o "/out/opt/cni/bin/${name}" "./${d}"
done
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh cni "${VERSION}" Apache-2.0 "${URL}" "cpe:2.3:a:linuxfoundation:container_network_interface_plugins:${VERSION#v}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
