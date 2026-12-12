# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# mdadm and mdmon, for software RAID.

FROM toolchain AS build
COPY --from=systemd-udevd / /
ARG VERSION=4.6
ARG SHA256=202a7525e6f2b44395a9ef2c561082c7d6d8204e9addfe3f6268bfb141efc093
ARG URL=https://github.com/md-raid-utilities/mdadm/archive/refs/tags/mdadm-${VERSION}.tar.gz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
make -j"$(nproc)" CXFLAGS="${CFLAGS}" CWFLAGS="-Wall" LDFLAGS="${LDFLAGS}" BINDIR=/usr/bin RUN_DIR=/run/mdadm mdadm mdmon
mkdir -p /out/usr/bin
install -m 0755 mdadm mdmon /out/usr/bin/
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh mdadm-pkg "${VERSION}" GPL-2.0-or-later "${URL}" "cpe:2.3:a:mdadm_project:mdadm:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
