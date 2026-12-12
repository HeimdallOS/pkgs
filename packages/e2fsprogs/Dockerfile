# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# e2fsprogs: the ext4 tools machined runs (mke2fs, e2fsck, resize2fs, tune2fs) and their libraries. The other tools are left out of the root filesystem.

FROM toolchain AS build
COPY --from=util-linux / /
ARG VERSION=1.47.4
ARG SHA256=fd5bf388cbdbe006a3d3b318d983b2948382440acc85a87f1e7d108653e8db0b
ARG URL=https://www.kernel.org/pub/linux/kernel/people/tytso/e2fsprogs/v${VERSION}/e2fsprogs-${VERSION}.tar.xz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
./configure --prefix=/usr --sbindir=/usr/bin --libdir=/usr/lib --sysconfdir=/etc --enable-elf-shlibs \
  --disable-libblkid --disable-libuuid --disable-uuidd --disable-fsck --disable-nls --disable-debugfs \
  --disable-imager --disable-defrag --disable-tdb --disable-fuse2fs --without-libarchive
make -j"$(nproc)"
make DESTDIR=/out install install-libs
cd /out/usr/bin
for f in *; do
  case "$f" in
    e2fsck|mke2fs|resize2fs|tune2fs|fsck.ext2|fsck.ext3|fsck.ext4|mkfs.ext2|mkfs.ext3|mkfs.ext4) ;;
    *) rm -f "$f" ;;
  esac
done
for t in 2 3 4; do ln -sf e2fsck "fsck.ext$t"; ln -sf mke2fs "mkfs.ext$t"; done
rm -rf /out/etc /out/usr/share/et /out/usr/share/ss /out/usr/lib/*.a
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh e2fsprogs "${VERSION}" "GPL-2.0-only AND LGPL-2.0-only AND BSD-3-Clause AND MIT" "${URL}" "cpe:2.3:a:e2fsprogs_project:e2fsprogs:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
