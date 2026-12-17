#!/bin/sh
# Extract Swift locally. No sudo, system installation or change to Xcode.
set -eu
cd "$(dirname "$0")/.."
if [ "$(uname -s)" != Darwin ]; then
    echo "Ce script utilise pkgutil et nécessite macOS." >&2
    exit 1
fi
if [ -x build/swift/bin/swiftc ]; then
    build/swift/bin/swiftc --version
    exit 0
fi
mkdir -p build
tmp=$(mktemp -d build/toolchain.XXXXXXXX)
trap 'rm -rf "$tmp"' EXIT
pkg="$tmp/swift.pkg"
url=https://download.swift.org/swift-6.2.3-release/xcode/swift-6.2.3-RELEASE/swift-6.2.3-RELEASE-osx.pkg
curl -fL --retry 2 -o "$pkg" "$url"
printf '%s  %s\n' c1ed84cf543286c549caaccc47e0b47d8c61c3c8fedbce1205dedcbebe7601a8 "$pkg" | shasum -a 256 -c -
pkgutil --check-signature "$pkg"
pkgutil --expand-full "$pkg" "$tmp/expanded"
test ! -e build/swift
mv "$tmp/expanded/swift-6.2.3-RELEASE-osx-package.pkg/Payload/usr" build/swift
build/swift/bin/swiftc --version
