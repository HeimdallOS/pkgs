# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# The build environment of every package: Alpine's compilers and build tools,
# with our own musl laid over Alpine's. Programs link against our libc.so, so
# they need the same C library as the root filesystem and nothing from
# Alpine. Nothing from this image reaches a node except what a package
# installs into /out.
#
# libgcc is linked statically: the root filesystem has no libgcc_s.

ARG ALPINE_IMAGE
FROM ${ALPINE_IMAGE} AS toolchain
RUN apk add --no-cache \
      autoconf automake bash bison build-base bzip2 cmake coreutils curl \
      diffutils findutils flex gawk gettext-dev gperf grep jq libtool \
      linux-headers m4 meson nasm patch perl pkgconf py3-elftools \
      py3-jinja2 python3 samurai sed tar texinfo xz zstd
COPY --from=musl / /
ENV CFLAGS="-O2 -pipe -fstack-protector-strong" \
    CXXFLAGS="-O2 -pipe -fstack-protector-strong" \
    LDFLAGS="-static-libgcc" \
    SOURCE_DATE_EPOCH=0 \
    CONFIGURE_FLAGS="--prefix=/usr --bindir=/usr/bin --sbindir=/usr/bin --libdir=/usr/lib --libexecdir=/usr/libexec --sysconfdir=/etc --localstatedir=/var --disable-static"
