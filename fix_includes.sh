#!/bin/bash

# Directory to search for header files
SEARCH_DIR="/Users/bencawood/Desktop/Avalon Xtra App/Avalon Xtra App/Pods"

# Find all header files and replace double quotes with angle brackets
find "$SEARCH_DIR" -name "*.h" -type f -exec sed -i '' 's/#include "\([a-zA-Z0-9_\/\.]*\)"/#include <\1>/g' {} +
find "$SEARCH_DIR" -name "*.h" -type f -exec sed -i '' 's/#import "\([a-zA-Z0-9_\/\.]*\)"/#import <\1>/g' {} +

echo "Fixed includes in headers."
