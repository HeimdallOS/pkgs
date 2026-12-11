#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# Turns the install tree of a package in /out into the layout of the
# HeimdallOS root filesystem and writes its SPDX document.
#
# The root filesystem keeps every program in /usr/bin and every library in
# /usr/lib: /bin, /sbin, /lib, /lib64 and /usr/sbin are symbolic links there.
# A package that installs into any of those directories is moved, because a
# real directory in the package would replace the link when the image copies
# the package into the root filesystem. Documentation is removed; nothing on
# a node reads it.
#
# Usage: finish.sh <name> <version> <SPDX license> <download URL> [<CPE>]

set -eu

name="$1"
version="$2"
license="$3"
url="$4"
cpe="${5:-}"
out=/out

move_into() {
  from="$1"
  to="$2"
  [ -e "${out}/${from}" ] || return 0
  if [ -L "${out}/${from}" ]; then
    rm "${out}/${from}"
    return 0
  fi
  mkdir -p "${out}/${to}"
  cp -a "${out}/${from}/." "${out}/${to}/"
  rm -rf "${out:?}/${from}"
}

move_into bin usr/bin
move_into sbin usr/bin
move_into usr/sbin usr/bin
move_into lib usr/lib
move_into lib64 usr/lib
move_into usr/lib64 usr/lib

rm -rf "${out}/usr/share/man" "${out}/usr/share/doc" "${out}/usr/share/info" \
  "${out}/usr/share/locale" "${out}/usr/share/gtk-doc" "${out}/usr/share/bash-completion" \
  "${out}/usr/share/zsh" "${out}/usr/share/fish"
find "${out}" -name '*.la' -delete

mkdir -p "${out}/usr/share/spdx"
purl="pkg:generic/${name}@${version}?download_url=${url}"
cpe_ref=""
if [ -n "${cpe}" ]; then
  cpe_ref=$(printf ',{"referenceCategory":"SECURITY","referenceType":"cpe23Type","referenceLocator":"%s"}' "${cpe}")
fi
created="$(date -u -d "@${SOURCE_DATE_EPOCH:-0}" +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || date -u +%Y-%m-%dT%H:%M:%SZ)"

cat > "${out}/usr/share/spdx/${SPDX_NAME:-${name}}.spdx.json" <<JSON
{
  "spdxVersion": "SPDX-2.3",
  "dataLicense": "CC0-1.0",
  "SPDXID": "SPDXRef-DOCUMENT",
  "name": "${name}",
  "documentNamespace": "https://github.com/HeimdallOS/pkgs/spdx/${name}-${version}",
  "creationInfo": {
    "creators": ["Organization: The HeimdallOS Authors", "Tool: HeimdallOS/pkgs finish.sh"],
    "created": "${created}"
  },
  "packages": [
    {
      "name": "${name}",
      "SPDXID": "SPDXRef-Package-${name}",
      "versionInfo": "${version}",
      "supplier": "Organization: The HeimdallOS Authors",
      "downloadLocation": "${url}",
      "filesAnalyzed": false,
      "licenseConcluded": "${license}",
      "licenseDeclared": "${license}",
      "copyrightText": "NOASSERTION",
      "externalRefs": [
        {"referenceCategory": "PACKAGE-MANAGER", "referenceType": "purl", "referenceLocator": "${purl}"}${cpe_ref}
      ]
    }
  ],
  "relationships": [
    {"spdxElementId": "SPDXRef-DOCUMENT", "relationshipType": "DESCRIBES", "relatedSpdxElement": "SPDXRef-Package-${name}"}
  ]
}
JSON
