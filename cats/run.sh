#!/bin/bash

# Usage: ./run.sh [-h] [-d] <ENV> <service> [additional cats parameters]
#   -h  send collections/<ENV>/<service>/headers.yaml
#   -d  use collections/<ENV>/<service>/reference_data.yaml
# collections/<ENV>/<service>/skipPaths.txt is applied automatically when present (normal runs only).
# Set CATS_CUSTOM_FUZZER=<file.yml> to run a custom fuzzer file instead (see run_security.sh).

HEADER_FLAG=false
DATA_FLAG=false

while getopts ":hd" opt; do
  case $opt in
    h)
      HEADER_FLAG=true
      ;;
    d)
      DATA_FLAG=true
      ;;
    \?)
      echo "Invalid option: -$OPTARG"
      exit 1
      ;;
  esac
done
shift $((OPTIND - 1))

if [ "$#" -lt 2 ]; then
    echo "Usage: $0 [-h] [-d] <ENV> <service> [additional cats parameters]"
    exit 1
fi

ENV=$(echo "$1" | tr '[:upper:]' '[:lower:]')
SERVICE=$(echo "$2" | tr '[:upper:]' '[:lower:]')
shift 2

if [ ! -d "collections/$ENV" ]; then
    echo "Error: Environment '$ENV' does not exist in the collections directory. Choose one of the following: $(ls collections)"
    exit 1
fi

SERVICE_DIR="collections/${ENV}/${SERVICE}"
CONFIG_JSON_FILE="${SERVICE_DIR}/path.json"

if [ ! -f "$CONFIG_JSON_FILE" ]; then
    echo "JSON file not found: $CONFIG_JSON_FILE"
    exit 1
fi

HOST=$(jq -r '.url' "$CONFIG_JSON_FILE")
OPENAPI_PATH=$(jq -r '.openapi_path' "$CONFIG_JSON_FILE")

mkdir -p tmp

CONTRACT_FILE="tmp/openapi.json"

if ! curl -fsSL "$HOST$OPENAPI_PATH" > "$CONTRACT_FILE"; then
    echo "Error: could not download the OpenAPI contract from $HOST$OPENAPI_PATH"
    exit 1
fi

EXTRA_ARGS=()
if [ "$HEADER_FLAG" = true ]; then
  EXTRA_ARGS+=(--headers="${SERVICE_DIR}/headers.yaml")
fi
if [ "$DATA_FLAG" = true ]; then
  EXTRA_ARGS+=(--refData="${SERVICE_DIR}/reference_data.yaml")
fi

SKIP_PATHS_FILE="${SERVICE_DIR}/skipPaths.txt"
# `cats run` (custom fuzzer mode) does not accept --skipPaths, so only apply it to normal runs.
if [ -f "$SKIP_PATHS_FILE" ] && [ -z "$CATS_CUSTOM_FUZZER" ]; then
  # Accept comma- or newline-separated entries; ignore blank lines and # comments.
  SKIP_PATHS=$(grep -v '^[[:space:]]*#' "$SKIP_PATHS_FILE" | tr '\n' ',' | tr -d '[:space:]' | sed -E 's/,+/,/g; s/^,//; s/,$//')
  if [ -n "$SKIP_PATHS" ]; then
    echo "Skipping paths: $SKIP_PATHS"
    EXTRA_ARGS+=(--skipPaths="$SKIP_PATHS")
  fi
fi

CATS_CMD=(./bin/cats)
if [ -n "$CATS_CUSTOM_FUZZER" ]; then
  CATS_CMD+=(run "$CATS_CUSTOM_FUZZER")
fi

"${CATS_CMD[@]}" --contract="$CONTRACT_FILE" --server="$HOST" "${EXTRA_ARGS[@]}" "$@"
