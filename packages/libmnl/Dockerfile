# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.

FROM toolchain AS build
ARG VERSION=1.0.5
ARG SHA256=274b9b919ef3152bfb3da3a13c950dd60d6e2bcd54230ffeca298d03b40d0525
ARG URL=https://netfilter.org/projects/libmnl/files/libmnl-${VERSION}.tar.bz2
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
./configure ${CONFIGURE_FLAGS}
make -j"$(nproc)"
make DESTDIR=/out install
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh libmnl "${VERSION}" LGPL-2.1-or-later "${URL}" "cpe:2.3:a:netfilter:libmnl:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
