# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# The flannel CNI plugin, built without cgo.

FROM go AS build
ARG VERSION=v1.10.0-flannel1
ARG SHA256=b1a71414443dc1890655857695db4260966b4588022ab4e3dd364e99b1f272d7
ARG URL=https://github.com/flannel-io/cni-plugin/archive/refs/tags/${VERSION}.tar.gz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
export CGO_ENABLED=0
mkdir -p /out/opt/cni/bin
go build -ldflags "-s -w -X github.com/flannel-io/cni-plugin/version.Version=${VERSION}" -o /out/opt/cni/bin/flannel .
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh flannel-cni "${VERSION}" Apache-2.0 "${URL}"

FROM scratch
COPY --from=build /out /
