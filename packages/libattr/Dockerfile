# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# libattr from the attr project, and /etc/xattr.conf. The attr tools are left out.

FROM toolchain AS build
ARG VERSION=2.6.0
ARG SHA256=6c8a2148a7b85043b68492bce43316b0e2e214fc4e628c7ede078e76e216330b
ARG URL=https://download.savannah.nongnu.org/releases/attr/attr-${VERSION}.tar.xz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
./configure ${CONFIGURE_FLAGS} --disable-nls
make -j"$(nproc)"
make DESTDIR=/out install
rm -rf /out/usr/bin
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh libattr "${VERSION}" LGPL-2.1-or-later "${URL}" "cpe:2.3:a:attr_project:attr:${VERSION}:*:*:*:*:*:*:*"

FROM scratch
COPY --from=build /out /
