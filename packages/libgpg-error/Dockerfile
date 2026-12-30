# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# libgpg-error, the error codes and locks libgcrypt needs. gpgrt-config stays in the package, because libgcrypt and cryptsetup find the libraries with it; the root filesystem takes /usr/lib only.

FROM toolchain AS build
ARG VERSION=1.62
ARG SHA256=d83366a8b18ed79fcd8225bf5711bf7091edde40728b6a490b8ad0a7c012efd7
ARG URL=https://gnupg.org/ftp/gcrypt/libgpg-error/libgpg-error-${VERSION}.tar.bz2
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
./configure ${CONFIGURE_FLAGS} --enable-threads=posix --disable-nls --disable-languages --disable-doc
make -j"$(nproc)"
make check
make DESTDIR=/out install
rm -rf /out/usr/bin/gpg-error /out/usr/bin/yat2m /out/usr/share
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh libgpg-error "${VERSION}" LGPL-2.1-or-later "${URL}" "cpe:2.3:a:gnupg:libgpg-error:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
