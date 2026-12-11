# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# The AppArmor parser, linked with its own libapparmor and the C++ runtime statically, so the root filesystem needs no C++ library.

FROM toolchain AS build
ARG VERSION=3.1.7
ARG SHA256=c6c161d6dbd99c2f10758ff347cbc6848223c7381f311de62522f22b0a16de64
ARG URL=https://launchpad.net/apparmor/3.1/${VERSION}/+download/apparmor-${VERSION}.tar.gz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
cd libraries/libapparmor
./configure --prefix=/usr --libdir=/usr/lib --disable-man-pages --without-python --without-perl --without-ruby --enable-static --disable-shared
make -j"$(nproc)" -C src
cd ../../parser
make -j"$(nproc)" LANGS= USE_SYSTEM=0 DISTRO=unknown EXTRA_CFLAGS="${CXXFLAGS}" LDFLAGS="${LDFLAGS} -static-libstdc++" apparmor_parser
mkdir -p /out/usr/bin /out/etc/apparmor /out/etc/apparmor.d/abi
install -m 0755 apparmor_parser /out/usr/bin/apparmor_parser
install -m 0644 parser.conf /out/etc/apparmor/parser.conf
install -m 0644 ../profiles/apparmor.d/abi/3.0 /out/etc/apparmor.d/abi/3.0
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh apparmor "${VERSION}" GPL-2.0-only "${URL}" "cpe:2.3:a:canonical:apparmor:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
