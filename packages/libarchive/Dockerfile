# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# libarchive, the library only. Sidero's build links liblzma, which the root filesystem does not ship; this one is built without lzma, so every library it needs is present. It has no cryptographic library either: only encrypted archives and digests inside archives need one.

FROM toolchain AS build
COPY --from=zlib / /
COPY --from=zstd / /
ARG VERSION=3.8.11
ARG SHA256=a3dc0872b1b39da34dc18ef1b944f0f11ffd37425d70ae04be679279f1cf43d2
ARG URL=https://github.com/libarchive/libarchive/releases/download/v${VERSION}/libarchive-${VERSION}.tar.xz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
./configure ${CONFIGURE_FLAGS} --disable-bsdtar --disable-bsdcpio --disable-bsdcat --disable-bsdunzip \
  --without-xml2 --without-expat --without-lzma --without-bz2lib --without-libb2 --without-lz4 \
  --without-iconv --without-mbedtls --without-nettle --without-openssl --with-zlib --with-zstd --disable-acl --disable-xattr
make -j"$(nproc)"
make DESTDIR=/out install
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh libarchive "${VERSION}" BSD-2-Clause "${URL}" "cpe:2.3:a:libarchive:libarchive:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
