# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# musl, the C library of the root filesystem. It is built on plain Alpine,
# because every other package is built against it. The layout follows the
# root filesystem: the dynamic loader is the real file in /usr/lib, and
# libc.so, libc.musl-<arch>.so.1 and ldd point at it.

ARG ALPINE_IMAGE
FROM ${ALPINE_IMAGE} AS build
RUN apk add --no-cache build-base
ARG VERSION=1.2.6
ARG SHA256=d585fd3b613c66151fc3249e8ed44f77020cb5e6c1e635a616d3f9f82460512a
ARG URL=https://musl.libc.org/releases/musl-${VERSION}.tar.gz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN ./configure --prefix=/usr --syslibdir=/usr/lib \
 && make -j"$(nproc)" \
 && make DESTDIR=/out install
RUN <<EOT
set -eu
arch="$(uname -m)"
cd /out/usr/lib
rm "ld-musl-${arch}.so.1"
mv libc.so "ld-musl-${arch}.so.1"
ln -s "/usr/lib/ld-musl-${arch}.so.1" libc.so
ln -s "ld-musl-${arch}.so.1" "libc.musl-${arch}.so.1"
mkdir -p /out/usr/bin
ln -s "/usr/lib/ld-musl-${arch}.so.1" /out/usr/bin/ldd
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh musl "${VERSION}" MIT "${URL}" "cpe:2.3:a:musl-libc:musl:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
