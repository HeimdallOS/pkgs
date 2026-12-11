# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.

FROM toolchain AS build
ARG VERSION=63
ARG SHA256=5d7967de62c5bfdc4f9f5ab06ce44c9e498bae021c7dac5792c0696e76aa9963
ARG URL=https://github.com/benhoyt/inih/archive/refs/tags/r${VERSION}.tar.gz
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}"
WORKDIR /src
RUN <<EOT
set -eux
meson setup build --prefix=/usr --libdir=lib --buildtype=release -Ddefault_library=shared -Ddistro_install=true -Dwith_INIReader=false
meson compile -C build
DESTDIR=/out meson install -C build
EOT
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh libinih "${VERSION}" BSD-3-Clause "${URL}"

FROM scratch
COPY --from=build /out /
