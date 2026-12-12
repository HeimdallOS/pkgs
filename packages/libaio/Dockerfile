# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# libaio, the Linux asynchronous I/O library used by LVM. The source comes from Debian's mirror of the upstream release, which is the same archive as pagure.io.

FROM toolchain AS build
ARG VERSION=0.3.113
ARG SHA256=2c44d1c5fd0d43752287c9ae1eb9c023f04ef848ea8d4aafa46e9aedb678200b
ARG URL=https://deb.debian.org/debian/pool/main/liba/libaio/libaio_${VERSION}.orig.tar.gz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
make -j"$(nproc)" prefix=/usr libdir=/usr/lib
make install DESTDIR=/out prefix=/usr libdir=/usr/lib
rm -f /out/usr/lib/libaio.a
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh libaio "${VERSION}" LGPL-2.1-or-later "${URL}" "cpe:2.3:a:libaio_project:libaio:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
