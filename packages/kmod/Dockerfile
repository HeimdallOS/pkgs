# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# kmod: libkmod and the kmod program, which the root filesystem installs as modprobe. The kernel checks module signatures; libkmod would use libcrypto only to print the signer in modinfo, so it is built without. Modules are not compressed.

FROM toolchain AS build
ARG VERSION=34.4
ARG SHA256=4c7942dda4793d08f975270322db582c9701438afd4d76ed9e6e7cf4094cb967
ARG URL=https://www.kernel.org/pub/linux/utils/kernel/kmod/kmod-${VERSION}.tar.xz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
meson setup build --prefix=/usr --sbindir=/usr/bin --libdir=/usr/lib --sysconfdir=/etc --buildtype=release \
  -Dzstd=disabled -Dxz=disabled -Dzlib=disabled -Dopenssl=disabled -Dmanpages=false -Ddocs=false \
  -Dbashcompletiondir=no -Dfishcompletiondir=no -Dzshcompletiondir=no -Dtools=true
meson compile -C build
DESTDIR=/out meson install -C build
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh kmod "${VERSION}" "LGPL-2.1-or-later AND GPL-2.0-or-later" "${URL}" "cpe:2.3:a:kernel:kmod:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
