#!/bin/bash
set -e

# Build the base Zephyr development image
# This image contains all the heavy dependencies and can be reused across projects

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "Building Zephyr base image..."
echo "This is a one-time build that may take several minutes."
echo ""

docker build \
    --tag zephyros-base:latest \
    --build-arg USERNAME=dev \
    --build-arg USER_UID=1001 \
    --build-arg ZEPHYR_SDK_VERSION=0.17.4 \
    --build-arg CLANGD_VERSION=17.0.3 \
    --build-arg RENODE_VERSION=1.16.1 \
    -f Dockerfile-base \
    .

echo ""
echo "✓ Base image built successfully!"
echo "  Image: zephyros-base:latest"
echo ""
echo "To use this image in VS Code Dev Containers:"
echo "  1. Update .devcontainer/devcontainer.json to use 'dockerfile: Dockerfile-dev'"
echo "  2. The dev container will now build in seconds instead of minutes"
echo ""
echo "To save the image for offline use:"
echo "  docker save zephyros-base:latest | gzip > zephyros-base.tar.gz"
echo ""
echo "To load the image on another machine:"
echo "  gunzip -c zephyros-base.tar.gz | docker load"
