# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# zlib-ng in zlib-compatible mode: provides libz.so.1.

FROM toolchain AS build
ARG VERSION=2.3.3
ARG SHA256=f9c65aa9c852eb8255b636fd9f07ce1c406f061ec19a2e7d508b318ca0c907d1
ARG URL=https://github.com/zlib-ng/zlib-ng/archive/refs/tags/${VERSION}.tar.gz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
./configure --prefix=/usr --libdir=/usr/lib --zlib-compat
make -j"$(nproc)"
make DESTDIR=/out install
rm -f /out/usr/lib/libz.a
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh zlib-ng "${VERSION}" Zlib "${URL}" "cpe:2.3:a:zlib-ng:zlib-ng:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
