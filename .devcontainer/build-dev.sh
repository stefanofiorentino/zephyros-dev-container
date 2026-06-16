#!/bin/bash
set -e

# Build the dev Zephyr development image
# This image extends the base image with Zephyr project setup
# It's fast to build since it layers on top of the cached base image

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "Building Zephyr dev image..."
echo "This extends the base image with Zephyr project environment."
echo ""

# Check that the base image exists
if ! docker image inspect zephyros-base:latest >/dev/null 2>&1; then
    echo "✗ Error: Base image 'zephyros-base:latest' not found!"
    echo ""
    echo "Please build the base image first:"
    echo "  ./build-base.sh"
    echo ""
    exit 1
fi

docker build \
    --tag zephyros-dev:latest \
    --build-arg USERNAME=dev \
    --build-arg ZEPHYR_SDK_VERSION=0.17.4 \
    --build-arg ZEPHYR_VERSION=v4.0.0 \
    -f Dockerfile-dev \
    .

echo ""
echo "✓ Dev image built successfully!"
echo "  Image: zephyros-dev:latest"
echo ""
echo "To use this image in VS Code Dev Containers:"
echo "  1. Update .devcontainer/devcontainer.json to use 'image: zephyros-dev:latest'"
echo "  2. Open the folder in VS Code with Dev Containers extension"
echo ""
echo "To save the image for offline use:"
echo "  docker save zephyros-dev:latest | gzip > zephyros-dev.tar.gz"
echo ""
echo "To load the image on another machine:"
echo "  gunzip -c zephyros-dev.tar.gz | docker load"
echo ""
