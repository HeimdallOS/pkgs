# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.

FROM toolchain AS build
COPY --from=libmnl / /
ARG VERSION=1.3.2
ARG SHA256=c97abc3409f8fa396b4462b2bb7f147a3a47a4ddc97cfa0b2f18890c9cfde8b0
ARG URL=https://netfilter.org/projects/libnftnl/files/libnftnl-${VERSION}.tar.xz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
./configure ${CONFIGURE_FLAGS}
make -j"$(nproc)"
make DESTDIR=/out install
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh libnftnl "${VERSION}" GPL-2.0-or-later "${URL}" "cpe:2.3:a:netfilter:libnftnl:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
