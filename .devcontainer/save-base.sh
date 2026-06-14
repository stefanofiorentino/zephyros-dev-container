#!/bin/bash
set -e

# Save the base image to a tarball for offline use or sharing
IMAGE_NAME="zephyros-base"
OUTPUT_FILE="${1:-zephyros-base.tar.gz}"

echo "Saving $IMAGE_NAME image to $OUTPUT_FILE..."

if ! docker image inspect "$IMAGE_NAME:latest" > /dev/null 2>&1; then
    echo "Error: Image '$IMAGE_NAME:latest' not found."
    echo "Build it first with: ./build-base.sh"
    exit 1
fi

docker save "$IMAGE_NAME:latest" | gzip > "$OUTPUT_FILE"

SIZE=$(du -h "$OUTPUT_FILE" | cut -f1)
echo "✓ Image saved to $OUTPUT_FILE ($SIZE)"
