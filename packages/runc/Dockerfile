# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# runc, linked statically with libseccomp, which is built from source here.

FROM go AS build
ARG VERSION=v1.6.0
ARG SHA256=e3ee6cd56e1a7ce9c21620d9a3dd04c18211ba369a8bc958c4c546d41f580ed5
ARG URL=https://github.com/opencontainers/runc/archive/refs/tags/${VERSION}.tar.gz
ARG LIBSECCOMP_VERSION=2.6.0
ARG LIBSECCOMP_SHA256=83b6085232d1588c379dc9b9cae47bb37407cf262e6e74993c61ba72d2a784dc
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN --mount=type=bind,from=hack,target=/hack <<EOT
set -eux
/hack/fetch.sh "https://github.com/seccomp/libseccomp/releases/download/v${LIBSECCOMP_VERSION}/libseccomp-${LIBSECCOMP_VERSION}.tar.gz" "${LIBSECCOMP_SHA256}" /tmp/libseccomp.tar.gz
mkdir -p /tmp/libseccomp
tar -xzf /tmp/libseccomp.tar.gz -C /tmp/libseccomp --strip-components=1
(cd /tmp/libseccomp && ./configure --prefix=/usr --libdir=/usr/lib --enable-static --disable-shared && make -j"$(nproc)" && make install)
make static COMMIT=heimdallos VERSION="${VERSION#v}" BUILDTAGS="seccomp urfave_cli_no_docs"
mkdir -p /out/usr/bin
install -m 0755 runc /out/usr/bin/runc
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh runc "${VERSION}" Apache-2.0 "${URL}" "cpe:2.3:a:linuxfoundation:runc:${VERSION#v}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
