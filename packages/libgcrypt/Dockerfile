# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# libgcrypt, the cryptographic library cryptsetup uses. It has no TLS and no X.509 code. The build runs upstream's known-answer tests of the ciphers, hashes and key derivation functions against our C library.

FROM toolchain AS build
COPY --from=libgpg-error / /
ARG VERSION=1.12.5
ARG SHA256=e44f3071bd66b6b06b7982af42bef28001984f7ea240f9fa74b575202686cbdd
ARG URL=https://gnupg.org/ftp/gcrypt/libgcrypt/libgcrypt-${VERSION}.tar.bz2
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
./configure ${CONFIGURE_FLAGS} --disable-doc
make -j"$(nproc)"
make -C tests check TESTS="version t-secmem basic hmac hashtest t-kdf random"
make DESTDIR=/out install
rm -rf /out/usr/bin /out/usr/share
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh libgcrypt "${VERSION}" LGPL-2.1-or-later "${URL}" "cpe:2.3:a:gnupg:libgcrypt:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
