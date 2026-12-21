# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.

FROM toolchain AS build
ARG VERSION=4.2
ARG SHA256=64926eebf90092dca21b14259a5301b7b98e7b1943e8a201c7d726084809b527
ARG URL=https://github.com/dosfstools/dosfstools/releases/download/v${VERSION}/dosfstools-${VERSION}.tar.gz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
./configure --prefix=/usr --sbindir=/usr/bin --enable-compat-symlinks
make -j"$(nproc)"
make DESTDIR=/out install
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh dosfstools "${VERSION}" GPL-3.0-or-later "${URL}" "cpe:2.3:a:dosfstools_project:dosfstools:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
