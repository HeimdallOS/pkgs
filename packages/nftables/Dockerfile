# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# nftables: the nft program and libnftables, with JSON support. Configuration files go to /usr/etc.

FROM toolchain AS build
COPY --from=libmnl / /
COPY --from=libnftnl / /
COPY --from=libjansson / /
ARG VERSION=1.1.7
ARG SHA256=a6fbf060d8d4fff001517a2b94f356bb4366bfbf0ba366366f9d27cc38caa58f
ARG URL=https://netfilter.org/projects/nftables/files/nftables-${VERSION}.tar.xz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
./configure --prefix=/usr --sbindir=/usr/bin --libdir=/usr/lib --sysconfdir=/usr/etc --disable-static \
  --with-json --with-mini-gmp --without-xtables --without-cli --disable-man-doc --disable-python
make -j"$(nproc)"
make DESTDIR=/out install
rm -rf /out/usr/share/nftables /out/usr/share/doc
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh nftables "${VERSION}" GPL-2.0-only "${URL}" "cpe:2.3:a:netfilter:nftables:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
