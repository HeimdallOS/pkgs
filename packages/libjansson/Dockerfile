# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.

FROM toolchain AS build
ARG VERSION=2.15.1
ARG SHA256=0c7114dc0b2d22a670724a1f95922029d7077c19dbf79a584cb8084d2f267f2f
ARG URL=https://github.com/akheron/jansson/releases/download/v${VERSION}/jansson-${VERSION}.tar.gz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
./configure ${CONFIGURE_FLAGS}
make -j"$(nproc)"
make DESTDIR=/out install
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh libjansson "${VERSION}" MIT "${URL}" "cpe:2.3:a:jansson_project:jansson:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
