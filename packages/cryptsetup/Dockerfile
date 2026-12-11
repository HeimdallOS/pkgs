# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# cryptsetup with the OpenSSL backend: cryptsetup, veritysetup, integritysetup and libcryptsetup.

FROM toolchain AS build
COPY --from=util-linux / /
COPY --from=lvm2 / /
COPY --from=libjson-c / /
COPY --from=libpopt / /
COPY --from=openssl / /
COPY --from=libcap / /
COPY --from=systemd-udevd / /
COPY --from=libaio / /
ARG VERSION=2.8.9
ARG SHA256=8667085a4f59174928948b501b4a2a68f7f1cce1cfe46170b8f40fa6534742b3
ARG URL=https://www.kernel.org/pub/linux/utils/cryptsetup/v2.8/cryptsetup-${VERSION}.tar.xz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
./configure ${CONFIGURE_FLAGS} --disable-asciidoc --disable-nls --disable-ssh-token --disable-external-tokens \
  --with-crypto_backend=openssl --disable-static-cryptsetup --disable-selinux --disable-udev --disable-libargon2 \
  --enable-internal-argon2 --with-tmpfilesdir=no
make -j"$(nproc)"
make DESTDIR=/out install
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh cryptsetup "${VERSION}" "GPL-2.0-or-later AND LGPL-2.1-or-later" "${URL}" "cpe:2.3:a:cryptsetup_project:cryptsetup:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
