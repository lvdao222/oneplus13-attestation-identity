#!/bin/sh
set -eu

cd "$(dirname "$0")"

VERSION=$(sed -n 's/^version=v//p' module.prop)
OUTPUT="OnePlus13-Attestation-Identity-${VERSION}.zip"

rm -f "$OUTPUT"
zip -r "$OUTPUT" \
  module.prop \
  post-fs-data.sh \
  README.md \
  LICENSE

printf 'Built %s\n' "$OUTPUT"
