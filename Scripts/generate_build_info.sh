#!/bin/bash

# Generate build information including commit hash
# This script updates the ContentView.swift file with the current commit hash

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# ContentView file path
CONTENT_VIEW_FILE="$PROJECT_DIR/SportsTracker/ContentView.swift"

# Get commit hash (short version)
COMMIT_HASH=$(git -C "$PROJECT_DIR" rev-parse --short HEAD 2>/dev/null || echo "unknown")

if [ -f "$CONTENT_VIEW_FILE" ]; then
    # Create a backup
    cp "$CONTENT_VIEW_FILE" "$CONTENT_VIEW_FILE.backup"
    
    # Replace the "dev" string with actual commit hash
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS version of sed
        sed -i '' 's/return "dev"/return "'"$COMMIT_HASH"'"/g' "$CONTENT_VIEW_FILE"
    else
        # Linux version of sed
        sed -i 's/return "dev"/return "'"$COMMIT_HASH"'"/g' "$CONTENT_VIEW_FILE"
    fi
    
    echo "Updated ContentView.swift with commit hash: $COMMIT_HASH"
else
    echo "Error: ContentView.swift not found at $CONTENT_VIEW_FILE"
    exit 1
fi