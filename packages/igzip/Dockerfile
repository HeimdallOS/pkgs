# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# ISA-L and its igzip program, the fast gzip of amd64 nodes.

FROM toolchain AS build
ARG VERSION=2.32.1
ARG SHA256=d9f7179ab0e14a3db9b610fac22793854a1435e8423ec9ce07f4cbedc5f92f5e
ARG URL=https://github.com/intel/isa-l/archive/refs/tags/v${VERSION}.tar.gz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
./autogen.sh
./configure ${CONFIGURE_FLAGS}
make -j"$(nproc)"
make DESTDIR=/out install
# Install the igzip command as well when the library install leaves it out.
if [ ! -e /out/usr/bin/igzip ]; then
  make programs/igzip
  ./libtool --mode=install install -D -m 0755 programs/igzip /out/usr/bin/igzip
fi
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh igzip "${VERSION}" BSD-3-Clause "${URL}"

FROM scratch
COPY --from=build /out /
