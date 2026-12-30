# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# Assembles the packages the way the HeimdallOS image does and checks that
# every program and library finds the libraries it needs, and that the main
# programs start and print their version. It runs the programs in a chroot
# of the assembled tree, so the check uses our C library and our libraries
# only. It then checks that our cryptsetup and the one nodes run today open
# each other's LUKS2 volumes; see test/rootfs/check-luks.sh.

FROM scratch AS rootfs
COPY --from=fhs / /
COPY --from=musl / /
COPY --from=ca-certificates / /
COPY --from=zlib /usr/lib /usr/lib
COPY --from=zstd /usr/lib /usr/lib
COPY --from=pcre2 / /
COPY --from=libcap / /
COPY --from=libattr / /
COPY --from=libaio / /
COPY --from=libgpg-error /usr/lib /usr/lib
COPY --from=libgpg-error /usr/share /usr/share
COPY --from=libgcrypt / /
COPY --from=libinih / /
COPY --from=libjansson / /
COPY --from=libjson-c / /
COPY --from=libmnl / /
COPY --from=libnftnl / /
COPY --from=libpopt / /
COPY --from=liburcu / /
COPY --from=libucontext / /
COPY --from=libsepol / /
COPY --from=libselinux / /
COPY --from=libarchive / /
COPY --from=igzip / /
COPY --from=util-linux /usr/lib /usr/lib
COPY --from=e2fsprogs / /
COPY --from=xfsprogs / /
COPY --from=dosfstools / /
COPY --from=systemd-udevd / /
COPY --from=kmod /usr/lib /usr/lib
COPY --from=kmod /usr/bin/kmod /usr/bin/modprobe
COPY --from=lvm2 / /
COPY --from=cryptsetup / /
COPY --from=mdadm / /
COPY --from=iptables / /
COPY --from=nftables / /
COPY --from=apparmor / /
COPY --from=containerd / /
COPY --from=runc / /
COPY --from=cni / /
COPY --from=flannel-cni / /

# The cryptsetup of the current releases, built by Sidero Labs with OpenSSL.
# Only the check runs it; it is a static program, so it brings its libcrypto.
FROM ghcr.io/siderolabs/cryptsetup:v1.15.0@sha256:4f345e9d499939fe265216c8cb44dbf1ff376b7824167795ce378f5d602b6c28 AS sidero-cryptsetup

FROM toolchain AS check
COPY --from=rootfs / /rootfs
COPY check.sh /check.sh
RUN /check.sh /rootfs
COPY --from=sidero-cryptsetup /usr/bin/cryptsetup.static /cryptsetup-sidero
COPY check-luks.sh /check-luks.sh
RUN /check-luks.sh /rootfs /cryptsetup-sidero

FROM scratch AS smoke
COPY --from=check /rootfs/usr/share/spdx /spdx
