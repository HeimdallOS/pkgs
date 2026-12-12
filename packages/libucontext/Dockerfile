# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.

FROM toolchain AS build
ARG VERSION=1.5.2
ARG SHA256=9230397327bbf580e04c9456d1509e9af19599c7f6deca7f75969ece6e9d598e
ARG URL=https://github.com/kaniini/libucontext/archive/refs/tags/libucontext-${VERSION}.tar.gz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
make -j"$(nproc)" ARCH="$(uname -m)"
make install ARCH="$(uname -m)" DESTDIR=/out prefix=/usr libdir=/usr/lib pkgconfigdir=/usr/lib/pkgconfig
rm -f /out/usr/lib/*.a
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh libucontext "${VERSION}" ISC "${URL}"

FROM scratch
COPY --from=build /out /
