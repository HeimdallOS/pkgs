#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# Checks an assembled root filesystem: every dynamically linked file finds
# its libraries, and the programs machined runs start.

set -euo pipefail

ROOT="$1"
failed=0

echo "== libraries"
while IFS= read -r -d '' file; do
  [[ "$(head -c 4 "${file}" | od -An -tx1 | tr -d ' \n')" == "7f454c46" ]] || continue
  readelf -d "${file}" 2>/dev/null | grep -q '(NEEDED)' || continue
  path="/${file#"${ROOT}"/}"
  if ! out="$(chroot "${ROOT}" /usr/bin/ldd "${path}" 2>&1)" || grep -q 'not found\|Error' <<<"${out}"; then
    echo "FAIL ${path}"
    sed 's/^/    /' <<<"${out}"
    failed=1
  fi
done < <(find "${ROOT}/usr" "${ROOT}/opt" -type f -print0)

echo "== programs"
# lvm reads these files at start-up, and there is no procfs in the root filesystem here.
mkdir -p "${ROOT}/proc"
for file in devices mounts; do
  cat "/proc/${file}" > "${ROOT}/proc/${file}"
done
while read -r cmd; do
  if out="$(chroot "${ROOT}" ${cmd} 2>&1)"; then
    echo "ok   ${cmd}: $(head -n1 <<<"${out}")"
  else
    echo "FAIL ${cmd}"
    sed 's/^/    /' <<<"${out}"
    failed=1
  fi
done <<'LIST'
/usr/bin/mke2fs -V
/usr/bin/e2fsck -V
/usr/bin/mkfs.xfs -V
/usr/bin/xfs_repair -V
/usr/bin/mkfs.fat --help
/usr/bin/cryptsetup --version
/usr/bin/veritysetup --version
/usr/bin/mdadm --version
/usr/bin/lvm lvmconfig --driverloaded n --type default devices/dir
/usr/bin/iptables-legacy --version
/usr/bin/iptables-nft --version
/usr/bin/nft --version
/usr/bin/udevadm --version
/usr/bin/modprobe --version
/usr/bin/apparmor_parser --version
/usr/bin/containerd --version
/usr/bin/runc --version
/usr/bin/igzip --version
LIST
rm "${ROOT}/proc/devices" "${ROOT}/proc/mounts"

exit "${failed}"
