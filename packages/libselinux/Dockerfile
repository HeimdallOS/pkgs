# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# libselinux. musl has no fts, so the library links musl-fts, built from
# source here, statically: the root filesystem needs no extra library.

FROM toolchain AS build
COPY --from=pcre2 / /
COPY --from=libsepol / /
ARG VERSION=3.11
ARG SHA256=73d419c6e20e874adaa4019372cbd097eecf4d276e13f27ec5e67d35c0bd203c
ARG URL=https://github.com/SELinuxProject/selinux/releases/download/${VERSION}/libselinux-${VERSION}.tar.gz
ARG FTS_VERSION=1.2.7
ARG FTS_SHA256=49ae567a96dbab22823d045ffebe0d6b14b9b799925e9ca9274d47d26ff482a6
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN --mount=type=bind,from=hack,target=/hack <<EOT
set -eux
/hack/fetch.sh "https://github.com/void-linux/musl-fts/archive/refs/tags/v${FTS_VERSION}.tar.gz" "${FTS_SHA256}" /tmp/fts.tar.gz
mkdir -p /tmp/fts
tar -xzf /tmp/fts.tar.gz -C /tmp/fts --strip-components=1
(cd /tmp/fts && ./bootstrap.sh && CFLAGS="${CFLAGS} -fPIC" ./configure --prefix=/usr --libdir=/usr/lib --enable-static --disable-shared && make -j"$(nproc)" && make install)
make -j"$(nproc)" PREFIX=/usr LIBDIR=/usr/lib SHLIBDIR=/usr/lib USE_PCRE2=y FTS_LDLIBS=/usr/lib/libfts.a
make install DESTDIR=/out PREFIX=/usr LIBDIR=/usr/lib SHLIBDIR=/usr/lib USE_PCRE2=y FTS_LDLIBS=/usr/lib/libfts.a
rm -rf /out/usr/bin /out/usr/sbin /out/sbin /out/usr/lib/libselinux.a
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh libselinux "${VERSION}" NOASSERTION "${URL}" "cpe:2.3:a:selinuxproject:libselinux:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
