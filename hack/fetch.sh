#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# Downloads an upstream source archive, checks its SHA-256 and unpacks it
# into /src without the top-level directory. With a third argument it saves
# the file under that name and does not unpack it. A download whose checksum
# does not match stops the build.
#
# Usage: fetch.sh <url> <sha256> [<file>]

set -eu

url="$1"
sum="$2"
dest="${3:-}"
tmp="/tmp/fetch.$$"

if command -v curl >/dev/null 2>&1; then
  curl -fsSL --retry 5 --retry-delay 5 --retry-all-errors -o "${tmp}" "${url}"
else
  wget -q -O "${tmp}" "${url}"
fi

if ! echo "${sum}  ${tmp}" | sha256sum -c - >/dev/null 2>&1; then
  echo "fetch: ${url} does not match the pinned SHA-256 ${sum}; got $(sha256sum "${tmp}" | cut -d' ' -f1)" >&2
  exit 1
fi

if [ -n "${dest}" ]; then
  mkdir -p "$(dirname "${dest}")"
  mv "${tmp}" "${dest}"
  exit 0
fi

mkdir -p /src
tar -xf "${tmp}" -C /src --strip-components=1
rm -f "${tmp}"
