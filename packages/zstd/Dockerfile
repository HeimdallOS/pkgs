# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# zstd: libzstd for the root filesystem, the zstd program for the builds.

FROM toolchain AS build
ARG VERSION=1.6.0
ARG SHA256=2ba599ae2a257976278e7e71e998433a387bfd18aa7b78678229fd5d84f5e9b8
ARG URL=https://github.com/facebook/zstd/releases/download/v${VERSION}/zstd-${VERSION}.tar.gz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
make -j"$(nproc)" HAVE_ZLIB=0 HAVE_LZMA=0 HAVE_LZ4=0
make install PREFIX=/usr LIBDIR=/usr/lib DESTDIR=/out HAVE_ZLIB=0 HAVE_LZMA=0 HAVE_LZ4=0
rm -f /out/usr/lib/libzstd.a
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh zstd "${VERSION}" "BSD-3-Clause OR GPL-2.0-only" "${URL}" "cpe:2.3:a:facebook:zstandard:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
