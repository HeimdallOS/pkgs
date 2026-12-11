# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.

FROM toolchain AS build
ARG VERSION=10.49
ARG SHA256=53c156e1ba416a20da8e65395daa132da0d80e76910424caca3fcdae7831d384
ARG URL=https://github.com/PCRE2Project/pcre2/releases/download/pcre2-${VERSION}/pcre2-${VERSION}.tar.bz2
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
./configure ${CONFIGURE_FLAGS}
make -j"$(nproc)"
make DESTDIR=/out install
rm -rf /out/usr/bin
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh pcre2 "${VERSION}" BSD-3-Clause "${URL}" "cpe:2.3:a:pcre:pcre2:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
