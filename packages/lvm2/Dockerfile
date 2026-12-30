# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# LVM2 and device-mapper: lvm, dmsetup, libdevmapper and liblvm2cmd, with udev synchronisation and the device-mapper udev rules.

FROM toolchain AS build
COPY --from=libaio / /
COPY --from=util-linux / /
COPY --from=libcap / /
COPY --from=systemd-udevd / /
ARG VERSION=2.03.44
ARG SHA256=42f829927d2d459f5733fcdb38a5bf2455a8b84072193092450a9c69d6596eca
ARG URL=https://sourceware.org/pub/lvm2/LVM2.${VERSION}.tgz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
# musl declares stdin, stdout and stderr as constants, so reopen the streams
# on /dev/null instead of assigning new ones.
sed -i -E 's/\((stdin|stdout|stderr) = fopen\(_PATH_DEVNULL, ("[rw]")\)\)/(freopen(_PATH_DEVNULL, \2, \1))/' tools/lvmcmdline.c
test "$(grep -cE 'freopen\(_PATH_DEVNULL, "[rw]", std(in|out|err)\)' tools/lvmcmdline.c)" -eq 3
# At start-up lvm also replaces stdin and stdout with streams of its own
# buffer size, by writing to those constants. They are read-only, so every
# command except `lvm version` crashed. Keep the streams of the C library.
sed -i -E 's/^(\tif \()(set_buffering)$/\10 \&\& \2/' lib/commands/toolcontext.c
test "$(grep -c '^\sif (0 && set_buffering$' lib/commands/toolcontext.c)" -eq 1
./configure --prefix=/usr --sbindir=/usr/bin --libdir=/usr/lib --libexecdir=/usr/libexec --sysconfdir=/etc \
  --with-confdir=/etc --localstatedir=/var --disable-static_link --disable-readline --disable-selinux \
  --enable-pkgconfig --enable-cmdlib --enable-udev_sync --enable-udev_rules --with-udevdir=/usr/lib/udev/rules.d \
  --with-default-dm-run-dir=/run --with-default-run-dir=/run/lvm --with-default-locking-dir=/run/lock/lvm \
  --with-thin=internal --with-cache=internal --with-vdo=internal --disable-dmeventd --disable-lvmpolld \
  --disable-use-lvmpolld --disable-notify-dbus --disable-dbus-service --disable-nls --with-symvers=no
make -j"$(nproc)"
make DESTDIR=/out install
# machined activates volume groups itself, with the same pvscan --vgonline
# call as this rule. Only the first caller learns that a group is complete,
# and the rule then runs systemd-run, which a node does not have, so with the
# rule in place no volume group would be activated at boot.
rm /out/usr/lib/udev/rules.d/69-dm-lvm.rules
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh lvm2 "${VERSION}" "GPL-2.0-only AND LGPL-2.1-only" "${URL}" "cpe:2.3:a:redhat:lvm2:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
