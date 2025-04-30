#!/bin/bash

if [ "$#" -lt 2 ]; then
    echo "Usage: $0 <ENV> <service> [additional cats parameters]"
    exit 1
fi

ENV=$(echo "$1" | tr '[:upper:]' '[:lower:]')
SERVICE=$(echo "$2" | tr '[:upper:]' '[:lower:]')
shift 2

if [ ! -d "collections/$ENV" ]; then
    echo "Error: Environment '$ENV' does not exist in the collections directory. Choose one of the following: $(ls collections)"
    exit 1
fi


CONFIG_JSON_FILE="collections/${ENV}/${SERVICE}/path.json"

if [ ! -f "$CONFIG_JSON_FILE" ]; then
    echo "JSON file not found: $CONFIG_JSON_FILE"
    exit 1
fi

HOST=$(jq -r '.url' "$CONFIG_JSON_FILE")
OPENAPI_PATH=$(jq -r '.openapi_path' "$CONFIG_JSON_FILE")

mkdir -p tmp

CONTRACT_FILE="tmp/openapi.json"

curl -sSL "$HOST$OPENAPI_PATH" > "$CONTRACT_FILE"

# Running custom fuzzers
#./bin/cats run fuzzers/security/default.yml --contract="$CONTRACT_FILE" --server="$HOST" "$@"

./bin/cats --contract="$CONTRACT_FILE" --server="$HOST" "$@"

exit 0