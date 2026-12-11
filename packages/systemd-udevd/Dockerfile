# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# systemd-udevd: udevadm, which is also systemd-udevd, libudev, the udev helper programs and rules, and the compiled hardware database. systemd builds on musl upstream; libblkid and libkmod are loaded at run time, as systemd does by default.

FROM toolchain AS build
COPY --from=util-linux / /
COPY --from=libcap / /
COPY --from=kmod / /
ARG VERSION=262.2
ARG SHA256=116432ee9dce9bfef4c7da7963c6de41899ab44197f2876ee99545707a5c7c1f
ARG URL=https://github.com/systemd/systemd/archive/refs/tags/v${VERSION}.tar.gz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
meson setup build --prefix=/usr --sbindir=/usr/bin --libdir=/usr/lib --sysconfdir=/etc --buildtype=release \
  -Dlibc=musl -Dmode=release -Dauto_features=disabled -Dstandalone-binaries=true -Dlink-udev-shared=false \
  -Dblkid=enabled -Dkmod=enabled -Dacl=disabled -Dselinux=disabled -Dapparmor=disabled -Dseccomp=disabled \
  -Dtests=false -Dinstall-tests=false -Dman=disabled -Dhtml=disabled -Dtranslations=false \
  -Dsysusers=false -Dtmpfiles=false -Dhwdb=true -Dlogind=false -Dhostnamed=false -Dlocaled=false \
  -Dtimedated=false -Dnetworkd=false -Dresolve=false -Dtimesyncd=false -Dmachined=false -Dportabled=false \
  -Dimportd=disabled -Dhomed=disabled -Duserdb=false -Dnss-myhostname=false -Dnss-mymachines=disabled \
  -Dnss-resolve=disabled -Dnss-systemd=false -Defi=false -Dbootloader=disabled -Dukify=disabled \
  -Dsbat-distro=heimdallos -Dfirstboot=false -Drandomseed=false -Dbacklight=false -Drfkill=false \
  -Dcoredump=false -Dpstore=false -Doomd=false -Dbinfmt=false -Dvconsole=false -Dquotacheck=false \
  -Dsysext=false -Dhibernate=false -Dldconfig=false -Denvironment-d=false -Dxdg-autostart=false \
  -Dcreate-log-dirs=false -Dmkdir-p=false
ninja -C build udevadm udev ata_id cdrom_id dmi_memory_id fido_id iocost mtd_probe scsi_id v4l_id
mkdir -p /out/usr/bin /out/usr/lib/udev/rules.d /out/usr/include
install -m 0755 build/udevadm /out/usr/bin/udevadm
ln -s udevadm /out/usr/bin/systemd-udevd
for p in ata_id cdrom_id dmi_memory_id fido_id iocost mtd_probe scsi_id v4l_id; do
  install -m 0755 "build/$p" "/out/usr/lib/udev/$p"
done
lib="$(cd build && ls libudev.so.1.*.* | head -n1)"
install -m 0755 "build/${lib}" "/out/usr/lib/${lib}"
ln -s "${lib}" /out/usr/lib/libudev.so.1
ln -s libudev.so.1 /out/usr/lib/libudev.so
install -m 0644 src/libudev/libudev.h /out/usr/include/libudev.h
mkdir -p /out/usr/lib/pkgconfig
install -m 0644 build/src/libudev/libudev.pc /out/usr/lib/pkgconfig/libudev.pc
for r in rules.d/*.rules build/rules.d/*.rules; do
  [ -f "$r" ] && install -m 0644 "$r" /out/usr/lib/udev/rules.d/
done
mkdir -p /tmp/hwdb/usr/lib/udev/hwdb.d
cp hwdb.d/*.hwdb /tmp/hwdb/usr/lib/udev/hwdb.d/
build/udevadm hwdb --update --root /tmp/hwdb
install -m 0444 /tmp/hwdb/usr/lib/udev/hwdb.bin /out/usr/lib/udev/hwdb.bin
EOT
RUN --mount=type=bind,from=hack,target=/hack SPDX_NAME=systemd /hack/finish.sh systemd-udevd "${VERSION}" "GPL-2.0-or-later AND LGPL-2.1-or-later" "${URL}" "cpe:2.3:a:systemd_project:systemd:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
