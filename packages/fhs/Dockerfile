# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# The directory tree of the root filesystem. Programs live in /usr/bin and
# libraries in /usr/lib; /bin, /sbin, /lib, /lib64, /usr/sbin and /usr/lib64
# are links there, so a path that a program expects in any of them works.

ARG ALPINE_IMAGE
FROM ${ALPINE_IMAGE} AS build
RUN <<EOT
set -eux
mkdir -p /out
cd /out
install -d -m 0755 dev etc opt proc run run/lock sys usr usr/bin usr/lib usr/src usr/var var var/log var/mail var/spool
install -d -m 0750 root
install -d -m 1777 tmp var/tmp
ln -s usr/bin bin
ln -s usr/bin sbin
ln -s usr/lib lib
ln -s usr/lib lib64
ln -s bin usr/sbin
ln -s lib usr/lib64
ln -s ../run var/run
ln -s ../run/lock var/lock
EOT

FROM scratch
COPY --from=build /out /
