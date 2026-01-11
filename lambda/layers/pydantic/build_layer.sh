#!/bin/bash

# Build script for Lambda layer
# This script installs dependencies into the python/ directory

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
LAYER_DIR="$SCRIPT_DIR/python"

echo "Building Lambda layer with Pydantic..."

# Clean up existing python directory
if [ -d "$LAYER_DIR" ]; then
    echo "Cleaning up existing python directory..."
    rm -rf "$LAYER_DIR"
fi

# Create python directory
mkdir -p "$LAYER_DIR"

# Install dependencies
echo "Installing dependencies..."
pip install -r "$SCRIPT_DIR/requirements.txt" -t "$LAYER_DIR" --upgrade

# Clean up unnecessary files to reduce layer size
echo "Cleaning up unnecessary files..."
find "$LAYER_DIR" -type d -name "tests" -exec rm -rf {} + 2>/dev/null || true
find "$LAYER_DIR" -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
find "$LAYER_DIR" -type f -name "*.pyc" -delete
find "$LAYER_DIR" -type f -name "*.pyo" -delete
find "$LAYER_DIR" -type d -name "*.dist-info" -exec rm -rf {} + 2>/dev/null || true

echo "Lambda layer build complete!"
echo "Layer size:"
du -sh "$LAYER_DIR"
