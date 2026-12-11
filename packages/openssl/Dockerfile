# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# OpenSSL: libcrypto and libssl. The image of the root filesystem leaves libssl out.

FROM toolchain AS build
ARG VERSION=4.1.1
ARG SHA256=cb6a1080edd2f71fd0cf785d57df479fe67998aa166151f407cb50e50db8fc62
ARG URL=https://github.com/openssl/openssl/releases/download/openssl-${VERSION}/openssl-${VERSION}.tar.gz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
./Configure --prefix=/usr --libdir=lib --openssldir=/etc/ssl shared no-tests no-docs no-static-engine
make -j"$(nproc)"
make DESTDIR=/out install_sw
rm -rf /out/usr/bin /out/usr/lib/libcrypto.a /out/usr/lib/libssl.a
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh openssl "${VERSION}" Apache-2.0 "${URL}" "cpe:2.3:a:openssl:openssl:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
