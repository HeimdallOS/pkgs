# syntax=docker/dockerfile:1.12
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# The Mozilla CA bundle, as published by the curl project, at
# /etc/ssl/certs/ca-certificates. The version is the date of the bundle.

FROM toolchain AS build
ARG VERSION=2026-12-03
ARG SHA256=e356a5219f234da64b8589947e3a6f1ed9fc0906358c8d354d804bf3c0ff2f12
ARG URL=https://curl.se/ca/cacert-${VERSION}.pem
RUN --mount=type=bind,from=hack,target=/hack /hack/fetch.sh "${URL}" "${SHA256}" /out/etc/ssl/certs/ca-certificates \
 && chmod 0644 /out/etc/ssl/certs/ca-certificates
RUN --mount=type=bind,from=hack,target=/hack /hack/finish.sh ca-certificates "${VERSION}" MPL-2.0 "${URL}"

FROM scratch
COPY --from=build /out /
