# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.

FROM toolchain AS build
ARG VERSION=0.19
ARG SHA256=37ad0249902e301bd9052bf712e511fcc6acff4ecaad4b5900aad9ce564e26de
ARG URL=https://s3.amazonaws.com/json-c_releases/releases/json-c-${VERSION}.tar.gz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
cmake -B build -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_BUILD_TYPE=Release \
  -DBUILD_STATIC_LIBS=OFF -DBUILD_TESTING=OFF -DBUILD_APPS=OFF -DDISABLE_EXTRA_LIBS=ON
cmake --build build -j"$(nproc)"
DESTDIR=/out cmake --install build
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh libjson-c "${VERSION}" MIT "${URL}" "cpe:2.3:a:json-c_project:json-c:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
