#!/bin/bash

# Modern build script for Raspberry Pi Jupyter container

set -e

IMAGE_NAME=${1:-"rpi-jupyter-modern"}
TAG=${2:-"latest"}
DOCKERFILE=${3:-"Dockerfile"}

echo "Building multi-platform image: ${IMAGE_NAME}:${TAG}"

# Check if buildx is available
if ! docker buildx version >/dev/null 2>&1; then
    echo "Docker buildx not available. Building for current platform only..."
    docker build -f "$DOCKERFILE" -t "${IMAGE_NAME}:${TAG}" .
else
    echo "Using buildx for multi-platform build..."
    
    # Create builder if it doesn't exist
    if ! docker buildx ls | grep -q "multiarch"; then
        docker buildx create --name multiarch --use
        docker buildx inspect multiarch --bootstrap
    fi
    
    # Build for multiple ARM architectures
    docker buildx build \
        --platform linux/arm64,linux/arm/v7 \
        --tag "${IMAGE_NAME}:${TAG}" \
        --file "$DOCKERFILE" \
        --push \
        .
fi

echo "Build completed successfully!"
echo "To run: docker run -d -p 8888:8888 ${IMAGE_NAME}:${TAG}"
