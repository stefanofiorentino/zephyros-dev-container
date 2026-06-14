#!/bin/bash
set -e

# Load the base image from a tarball
INPUT_FILE="${1:-zephyros-base.tar.gz}"

if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: File '$INPUT_FILE' not found."
    exit 1
fi

echo "Loading image from $INPUT_FILE..."

gunzip -c "$INPUT_FILE" | docker load

echo "✓ Image loaded successfully!"
echo ""
echo "Verify with: docker images | grep zephyros-base"
