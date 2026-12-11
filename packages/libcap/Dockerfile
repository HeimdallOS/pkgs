# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# libcap and libpsx. The tools (setcap, getcap, capsh) are not part of the root filesystem.

FROM toolchain AS build
ARG VERSION=2.78
ARG SHA256=0d621e562fd932ccf67b9660fb018e468a683d7b827541df27813228c996bb11
ARG URL=https://www.kernel.org/pub/linux/libs/security/linux-privs/libcap2/libcap-${VERSION}.tar.xz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
make -j"$(nproc)" prefix=/usr lib=lib GOLANG=no RAISE_SETFCAP=no SHARED=yes
make install DESTDIR=/out prefix=/usr lib=lib GOLANG=no RAISE_SETFCAP=no SHARED=yes
rm -rf /out/usr/sbin /out/sbin /out/usr/bin /out/usr/lib/libcap.a /out/usr/lib/libpsx.a
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh libcap "${VERSION}" "BSD-3-Clause OR GPL-2.0-only" "${URL}" "cpe:2.3:a:libcap_project:libcap:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
