#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# Compares the files of one of our packages with the files of the package of
# the same name that Sidero Labs publishes. It reads the built images only:
# path, type, mode and link target of every entry. Headers, static
# libraries, pkg-config files and SPDX documents are left out, because the
# root filesystem does not keep them.
#
# Usage: hack/compare-sidero.sh <name> <our package tar> [<sidero image>]
#
# <our package tar> is the output of `docker buildx bake <name>` with
# `--set <name>.output=type=tar,dest=<file>`. Prints a unified diff of the
# two lists and exits 0 even when they differ; the caller decides.

set -euo pipefail

NAME="$1"
OURS="$2"
SIDERO_VERSION="${SIDERO_VERSION:-v1.15.0}"
PLATFORM="${PLATFORM:-linux/amd64}"

case "${NAME}" in
  mdadm) sidero_name=mdadm-pkg ;;
  *) sidero_name="${NAME}" ;;
esac
SIDERO="${3:-ghcr.io/siderolabs/${sidero_name}:${SIDERO_VERSION}}"

# list prints "path type mode [-> target]" for every entry of a tar stream.
list() {
  tar -tvf - | awk '{
      type = substr($1, 1, 1); mode = substr($1, 2, 9)
      path = $6; sub(/^\.?\//, "", path); sub(/\/$/, "", path)
      if (path == "" || path == ".") next
      line = path " " type " " mode
      if (type == "l") line = line " -> " $8
      print line
    }' | grep -Ev '^(usr/include|usr/lib/pkgconfig|usr/share/pkgconfig|usr/lib/cmake|usr/share/spdx)(/| )|\.(a|la) ' \
    | LC_ALL=C sort -u
}

diff -u --label "sidero/${sidero_name}" --label "heimdall/${NAME}" \
  <(crane export --platform "${PLATFORM}" "${SIDERO}" - | list) \
  <(list < "${OURS}") || true
