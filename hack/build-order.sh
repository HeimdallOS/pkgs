#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# Prints the packages of the default bake group in build order: every
# package comes after the packages it builds against. CI builds them one by
# one in this order so that each package gets its own log and build time.

set -euo pipefail

docker buildx bake --progress=quiet --print default 2>/dev/null | jq -r '
  .target
  | to_entries[]
  | .key as $name
  | (.value.contexts // {} | to_entries[] | select(.value | startswith("target:")) | "\(.value | ltrimstr("target:")) \($name)"),
    "\($name) \($name)"
' | tsort | grep -Ev '^(toolchain|go)$'
