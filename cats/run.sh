#!/bin/bash

# Check if the service parameter is provided
if [ "$#" -lt 2 ]; then
    echo "Usage: $0 <ENV> <service> [additional cats parameters]"
    exit 1
fi

# Capture the service parameter
ENV=$(echo "$1" | tr '[:upper:]' '[:lower:]')
SERVICE=$(echo "$2" | tr '[:upper:]' '[:lower:]')
shift 2

if [ ! -d "collections/$ENV" ]; then
    echo "Error: Environment '$ENV' does not exist in the collections directory. Choose one of the following: $(ls collections)"
    exit 1
fi

# Construct the JSON file path
CONFIG_JSON_FILE="collections/${ENV}/${SERVICE}.json"

# Check if the JSON file exists
if [ ! -f "$CONFIG_JSON_FILE" ]; then
    echo "JSON file not found: $CONFIG_JSON_FILE"
    exit 1
fi

# Parse the JSON file using jq (ensure jq is installed)
HOST=$(jq -r '.url' "$CONFIG_JSON_FILE")
OPENAPI_PATH=$(jq -r '.openapi_path' "$CONFIG_JSON_FILE")

mkdir -p tmp

CONTRACT_FILE="tmp/openapi.json"

curl -sSL "$HOST$OPENAPI_PATH" > "$CONTRACT_FILE"


./bin/cats --contract="$CONTRACT_FILE" --server="$HOST" "$@"

exit 0