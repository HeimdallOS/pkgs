# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# iptables in both the legacy and the nf_tables variants, with their libraries and extensions. Configuration files go to /usr/etc, the read-only part of /etc on a node.

FROM toolchain AS build
COPY --from=libmnl / /
COPY --from=libnftnl / /
ARG VERSION=1.8.13
ARG SHA256=1afcd33da9e8f913ace6a2126788162e207e26f5d5e29c6573c0e581ffc58b99
ARG URL=https://netfilter.org/projects/iptables/files/iptables-${VERSION}.tar.xz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
./configure --prefix=/usr --sbindir=/usr/bin --libdir=/usr/lib --sysconfdir=/usr/etc --with-xtlibdir=/usr/lib/xtables \
  --enable-libipq --enable-nftables --disable-nfsynproxy --disable-static
make -j"$(nproc)"
make DESTDIR=/out install
# The plain iptables and ip6tables commands use the nftables back end; the legacy
# back end stays available under its -legacy names.
cd /out/usr/bin 2>/dev/null || cd /out/usr/sbin
for f in iptables iptables-restore iptables-save ip6tables ip6tables-restore ip6tables-save; do
  ln -sf xtables-nft-multi "${f}"
done
rm -f iptables-xml iptables-apply ip6tables-apply
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh iptables "${VERSION}" GPL-2.0-or-later "${URL}" "cpe:2.3:a:netfilter:iptables:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
