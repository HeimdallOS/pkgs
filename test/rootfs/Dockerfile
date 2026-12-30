# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# Assembles the packages the way the HeimdallOS image does and checks that
# every program and library finds the libraries it needs, and that the main
# programs start and print their version. It runs the programs in a chroot
# of the assembled tree, so the check uses our C library and our libraries
# only.

# Only amd64 nodes have igzip.
FROM igzip AS igzip-amd64
FROM scratch AS igzip-arm64
FROM igzip-${TARGETARCH} AS igzip-files

FROM scratch AS rootfs
COPY --from=fhs / /
COPY --from=musl / /
COPY --from=ca-certificates / /
COPY --from=zlib /usr/lib /usr/lib
COPY --from=zstd /usr/lib /usr/lib
COPY --from=openssl / /
COPY --from=pcre2 / /
COPY --from=libcap / /
COPY --from=libattr / /
COPY --from=libaio / /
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
COPY --from=igzip-files / /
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

FROM toolchain AS check
COPY --from=rootfs / /rootfs
COPY check.sh /check.sh
RUN /check.sh /rootfs

FROM scratch AS smoke
COPY --from=check /rootfs/usr/share/spdx /spdx
