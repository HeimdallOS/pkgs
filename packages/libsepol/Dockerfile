# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.

FROM toolchain AS build
ARG VERSION=3.11
ARG SHA256=79f3d2c88f44b7eb5cf54d9792e03232297e17f97a179163f2750099a00f164d
ARG URL=https://github.com/SELinuxProject/selinux/releases/download/${VERSION}/libsepol-${VERSION}.tar.gz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
make -j"$(nproc)" PREFIX=/usr LIBDIR=/usr/lib SHLIBDIR=/usr/lib
make install DESTDIR=/out PREFIX=/usr LIBDIR=/usr/lib SHLIBDIR=/usr/lib
rm -rf /out/usr/bin /out/usr/lib/libsepol.a
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh libsepol "${VERSION}" LGPL-2.1-or-later "${URL}" "cpe:2.3:a:selinuxproject:libsepol:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
