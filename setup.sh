#!/bin/bash

OS=$(uname | tr '[:upper:]' '[:lower:]')

case $OS in
    darwin) OS="macos";;
    linux) OS="linux";;
    *) echo "Unsupported OS: $OS"; exit 1;;
esac

ARCH=$(uname -m)

case $ARCH in
    x86_64) ARCH="amd64";;
    aarch64) ARCH="arm64";;
    arm64) ARCH="arm64";;
    *) echo "Unsupported architecture: $ARCH"; exit 1;;
esac

VERSION="${CATS_VERSION:-15.6.0}"

FILENAME="cats_${OS}_${ARCH}_${VERSION}.tar.gz"

mkdir -p bin
rm -f bin/cats

echo "Downloading cats-${VERSION}..."

tar xvzf - < <(curl -sSL "https://github.com/Endava/cats/releases/download/cats-${VERSION}/${FILENAME}")

mv cats bin/

echo "Installed cats-${VERSION} successfully!"

exit 0