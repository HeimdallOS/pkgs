# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.

FROM toolchain AS build
ARG VERSION=0.15.7
ARG SHA256=2556b83adc0f9b3ac8024e613e17d014d04c4c49110604ce55fcb14eae32edd3
ARG URL=https://lttng.org/files/urcu/userspace-rcu-${VERSION}.tar.bz2
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
./configure ${CONFIGURE_FLAGS}
make -j"$(nproc)"
make DESTDIR=/out install
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh liburcu "${VERSION}" LGPL-2.1-or-later "${URL}" "cpe:2.3:a:lttng:userspace_rcu:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
