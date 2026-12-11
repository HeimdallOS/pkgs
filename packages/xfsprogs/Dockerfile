# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# xfsprogs: mkfs.xfs, xfs_repair, xfs_growfs and the other XFS tools.

FROM toolchain AS build
COPY --from=util-linux / /
COPY --from=libinih / /
COPY --from=liburcu / /
ARG VERSION=7.3.0
ARG SHA256=310c11e9e1d336064921cc123de5c84a331d5abe3c3b82aeadb89a191d34b449
ARG URL=https://www.kernel.org/pub/linux/utils/fs/xfs/xfsprogs/xfsprogs-${VERSION}.tar.xz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
./configure --prefix=/usr --sbindir=/usr/bin --libdir=/usr/lib --libexecdir=/usr/libexec --sysconfdir=/etc \
  --disable-gettext --disable-libicu --enable-lib64=no --enable-editline=no \
  --with-systemd-unit-dir=no --with-udev-rule-dir=no --with-crond-dir=no
make -j"$(nproc)"
make DESTDIR=/out install install-dev
rm -f /out/usr/lib/libhandle.a /out/usr/lib/libhandle.so
# The shell wrappers need a shell and tools the node does not have; keep the compiled programs.
for f in fsck.xfs xfs_admin xfs_bmap xfs_freeze xfs_info xfs_metadump xfs_mkfile xfs_ncheck xfs_property xfs_protofile xfs_scrub_all; do
  rm -f "/out/usr/bin/${f}" "/out/usr/sbin/${f}"
done
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh xfsprogs "${VERSION}" "GPL-2.0-only AND LGPL-2.1-only" "${URL}" "cpe:2.3:a:sgi:xfsprogs:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
