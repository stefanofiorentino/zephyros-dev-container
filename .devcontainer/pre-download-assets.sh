#!/bin/bash
# Pre-download Docker build assets to host cache folders
# Run this once before building the container to avoid slow downloads during build

set -e

ZEPHYR_SDK_VERSION="${ZEPHYR_SDK_VERSION:-0.17.4}"
CLANGD_VERSION="${CLANGD_VERSION:-17.0.3}"
RENODE_VERSION="${RENODE_VERSION:-1.16.1}"

# Create cache directories
mkdir -p "$HOME/.cache/zephyr-sdk"
mkdir -p "$HOME/.cache/clangd"
mkdir -p "$HOME/.cache/renode"

echo "Downloading Zephyr SDK ${ZEPHYR_SDK_VERSION}..."
SDK_URL="https://github.com/zephyrproject-rtos/sdk-ng/releases/download/v${ZEPHYR_SDK_VERSION}/zephyr-sdk-${ZEPHYR_SDK_VERSION}_linux-x86_64.tar.xz"
if [ ! -f "$HOME/.cache/zephyr-sdk/zephyr-sdk-${ZEPHYR_SDK_VERSION}_linux-x86_64.tar.xz" ]; then
    wget -O "$HOME/.cache/zephyr-sdk/zephyr-sdk-${ZEPHYR_SDK_VERSION}_linux-x86_64.tar.xz" "$SDK_URL"
else
    echo "Zephyr SDK already downloaded, skipping."
fi

echo "Downloading SHA256 sum..."
SHA_URL="https://github.com/zephyrproject-rtos/sdk-ng/releases/download/v${ZEPHYR_SDK_VERSION}/sha256.sum"
if [ ! -f "$HOME/.cache/zephyr-sdk/sha256.sum" ]; then
    wget -O "$HOME/.cache/zephyr-sdk/sha256.sum" "$SHA_URL"
else
    echo "SHA256 sum already downloaded, skipping."
fi

echo "Verifying Zephyr SDK..."
cd "$HOME/.cache/zephyr-sdk"
shasum --check --ignore-missing < sha256.sum

echo "Downloading clangd ${CLANGD_VERSION}..."
CLANGD_URL="https://github.com/clangd/clangd/releases/download/${CLANGD_VERSION}/clangd-linux-${CLANGD_VERSION}.zip"
if [ ! -f "$HOME/.cache/clangd/clangd-linux-${CLANGD_VERSION}.zip" ]; then
    wget -O "$HOME/.cache/clangd/clangd-linux-${CLANGD_VERSION}.zip" "$CLANGD_URL"
else
    echo "clangd already downloaded, skipping."
fi

echo "Downloading Renode ${RENODE_VERSION}..."
RENODE_URL="https://github.com/renode/renode/releases/download/v${RENODE_VERSION}/renode_${RENODE_VERSION}_amd64.deb"
if [ ! -f "$HOME/.cache/renode/renode_${RENODE_VERSION}_amd64.deb" ]; then
    wget -O "$HOME/.cache/renode/renode_${RENODE_VERSION}_amd64.deb" "$RENODE_URL"
else
    echo "Renode already downloaded, skipping."
fi

echo ""
echo "All assets downloaded to:"
echo "  - $HOME/.cache/zephyr-sdk/"
echo "  - $HOME/.cache/clangd/"
echo "  - $HOME/.cache/renode/"
echo ""
echo "You can now build the container without downloading these files again."
