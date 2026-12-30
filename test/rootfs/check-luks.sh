#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# Checks that our cryptsetup and another build of it, with another
# cryptographic library, work on the same LUKS2 volumes. A node keeps its
# encrypted volumes when it is upgraded, and again when it is rolled back, so
# both directions matter:
#
#   upgrade    the other build formats, ours opens and changes the keys
#   rollback   ours formats and changes the keys, the other build opens
#
# The volumes are files. Opening one with --test-passphrase derives the key,
# decrypts the key slot and verifies the volume key, without device-mapper.
# Equal volume keys then mean that the kernel decrypts the same data. The
# options are the ones machined passes (go-blockdevice, encryption/luks).
#
# Not covered: the xchacha12 and xchacha20 ciphers, whose key slots cryptsetup
# encrypts through the kernel, and activation of a volume. Both need a node.
#
# Usage: check-luks.sh <assembled root filesystem> <static cryptsetup>

set -euo pipefail

ROOT="$1"
OTHER="$2"

WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT

# Ours runs with the libraries of the assembled tree. The C library is the
# same one; the toolchain image has it installed.
ours() { LD_LIBRARY_PATH="${ROOT}/usr/lib" "${ROOT}/usr/bin/cryptsetup" "$@"; }
other() { "${OTHER}" "$@"; }

key() { printf '%s' "$1"; }

# format <build> <volume> <key>, in key slot 0
format() {
  truncate -s 64M "$2"
  key "$3" | "$1" luksFormat --type luks2 --key-file=- "--keyfile-size=${#3}" \
    -c aes-xts-plain64 "$2" --key-slot=0 --key-size=512 --batch-mode
}

# opens <build> <volume> <key> [<option>...]
opens() {
  key "$3" | "$1" luksOpen --test-passphrase "$2" --key-file=- "--keyfile-size=${#3}" "${@:4}"
}

# add_key <build> <volume> <key> <new key>, in key slot 1
add_key() {
  key "$3$4" | "$1" luksAddKey "$2" --key-file=- "--keyfile-size=${#3}" \
    --new-keyfile=- "--new-keyfile-size=${#4}" --key-slot=1 --batch-mode
}

# volume_key <build> <volume> <key> <file>
volume_key() {
  key "$3" | "$1" luksDump --dump-volume-key --volume-key-file "$4" "$2" \
    --key-file=- "--keyfile-size=${#3}" --batch-mode >/dev/null
}

# rejects <build> <volume> <key>: machined takes exit code 2 for a wrong key
# and tries the next one; any other code is an error to it.
rejects() {
  local code=0
  opens "$1" "$2" "$3" 2>/dev/null || code=$?
  if [[ "${code}" -ne 2 ]]; then
    echo "FAIL $1 exits with ${code} instead of 2 for a key that does not open the volume" >&2
    return 1
  fi
}

# backend <build> <volume> <key>: the cryptographic library the build uses
backend() {
  local debug
  debug="$(opens "$1" "$2" "$3" --debug 2>&1)"
  sed -n 's/^# Crypto backend (\([A-Za-z]*\).*/\1/p' <<<"${debug}"
}

# exchange <first build> <second build>
exchange() {
  local first="$1" second="$2" volume="${WORK}/$1.img"
  local token='{"type":"sideroKMS","keyslots":["1"],"sealedData":"dGVzdA=="}'

  format "${first}" "${volume}" first-key
  opens "${second}" "${volume}" first-key
  rejects "${second}" "${volume}" wrong-key
  echo "ok   ${second} opens a volume of ${first} and rejects a wrong key"

  volume_key "${first}" "${volume}" first-key "${WORK}/${first}.first.key"
  volume_key "${second}" "${volume}" first-key "${WORK}/${first}.second.key"
  [[ "$(stat -c %s "${WORK}/${first}.first.key")" -eq 64 ]]
  cmp "${WORK}/${first}.first.key" "${WORK}/${first}.second.key"
  echo "ok   both read the same volume key"

  add_key "${second}" "${volume}" first-key second-key
  key "${token}" | "${second}" token import -q "${volume}" --token-id 1 --json-file=- --token-replace
  opens "${first}" "${volume}" second-key
  [[ "$("${first}" token export -q "${volume}" --token-id 1 --json-file=- | jq -r .sealedData)" == "dGVzdA==" ]]
  echo "ok   ${first} opens the volume with the key ${second} added and reads its token"

  key second-key | "${second}" luksKillSlot -q "${volume}" 0 --key-file=- --keyfile-size=10
  rejects "${first}" "${volume}" first-key
  opens "${first}" "${volume}" second-key
  echo "ok   ${first} rejects the key ${second} removed"
}

echo "== LUKS2 volumes"
echo "ours:  $(ours --version)"
echo "other: $(other --version)"

exchange other ours
exchange ours other

# The comparison proves something only while the libraries differ.
echo "== libraries: ours $(backend ours "${WORK}/ours.img" second-key), other $(backend other "${WORK}/ours.img" second-key)"
[[ "$(backend ours "${WORK}/ours.img" second-key)" == gcrypt ]]
[[ "$(backend other "${WORK}/ours.img" second-key)" == OpenSSL ]]
