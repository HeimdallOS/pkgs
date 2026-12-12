# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# util-linux, only the libraries the root filesystem needs: libblkid, libmount and libuuid.

FROM toolchain AS build
ARG VERSION=2.42.4
ARG SHA256=fbd62a100ab7bb8746ba0661255c3c48185b1e9021507c624da01fbc696330ec
ARG URL=https://www.kernel.org/pub/linux/utils/util-linux/v2.42/util-linux-${VERSION}.tar.xz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
./configure ${CONFIGURE_FLAGS} --disable-all-programs --enable-libblkid --enable-libmount --enable-libuuid \
  --disable-nls --without-python --without-systemd --without-udev --without-ncurses --without-readline \
  --disable-liblastlog2 --disable-asciidoc
make -j"$(nproc)"
make DESTDIR=/out install
rm -rf /out/usr/bin
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh util-linux "${VERSION}" "GPL-2.0-or-later AND LGPL-2.1-or-later AND BSD-3-Clause" "${URL}" "cpe:2.3:a:kernel:util-linux:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
