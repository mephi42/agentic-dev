#!/bin/sh
# Usage: rust.sh [VERSION]
set -e -u -x
version=${1:-}
if [ -z "$version" ]; then
    exit 0
fi
apt-get update
apt-get install -y --no-install-recommends ca-certificates curl gzip
triple="$(uname -m)-unknown-linux-gnu"
curl -sSf "https://static.rust-lang.org/dist/rust-$version-$triple.tar.gz" |
    tar -xz -C /tmp
"/tmp/rust-$version-$triple/install.sh"
rm -rf "/tmp/rust-$version-$triple"
