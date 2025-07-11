#!/bin/bash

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

EXTRA_ARGS=()
if [ "$HEADER_FLAG" = true ]; then
  EXTRA_ARGS+=(--headers="collections/${ENV}/${SERVICE}/headers.yaml")
fi
if [ "$DATA_FLAG" = true ]; then
  EXTRA_ARGS+=(--refData="collections/${ENV}/${SERVICE}/reference_data.yaml")
fi

./bin/cats --contract="$CONTRACT_FILE" --server="$HOST" "${EXTRA_ARGS[@]}" "$@"