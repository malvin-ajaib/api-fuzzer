#!/bin/bash

# Usage: ./run.sh [-h] [-d] [-r] [-n] [-t] <ENV> <service> [additional cats parameters]
#   -h  send collections/<ENV>/<service>/headers.yaml
#   -d  use collections/<ENV>/<service>/reference_data.yaml
#   -r  re-download the stored contract_file from url + openapi_path before running
#   -n  negative tests only: skip fuzzers that send valid data and expect 2XX
#   -t  log in with get_token.py first, and let CATS refresh the token every AUTH_REFRESH_SECONDS (default 300)
#       (headers set to auth_script get the token)
# collections/<ENV>/<service>/skipPaths.txt, paths.txt and skipFuzzers.txt are applied automatically when present (normal runs only).
# Set CATS_CUSTOM_FUZZER=<file.yml> to run a custom fuzzer file instead (see run_security.sh).

HEADER_FLAG=false
DATA_FLAG=false

REFRESH_FLAG=false
NEGATIVE_FLAG=false
TOKEN_FLAG=false

# Fuzzers that send valid data and expect a 2XX response (skipped with -n).
POSITIVE_FUZZERS="HappyPath,OnlyRequiredFields,DefaultValuesInFields,ExamplesFields,IterateThroughEnumValuesFields,MinLengthExactValuesInStringFields,MaxLengthExactValuesInStringFields,MinimumExactNumbersInNumericFields,MaximumExactNumbersInNumericFields,AllFieldsAtMaxBoundary"

while getopts ":hdrnt" opt; do
  case $opt in
    t)
      TOKEN_FLAG=true
      ;;
    r)
      REFRESH_FLAG=true
      ;;
    n)
      NEGATIVE_FLAG=true
      ;;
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
    echo "Usage: $0 [-h] [-d] [-r] [-n] [-t] <ENV> <service> [additional cats parameters]"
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
OPENAPI_PATH=$(jq -r '.openapi_path // empty' "$CONFIG_JSON_FILE")
# Optional: where to download the spec from, when it differs from url (e.g. requests go through a gateway).
OPENAPI_HOST=$(jq -r '.openapi_host // .url' "$CONFIG_JSON_FILE")
# Optional: a spec file kept in the service folder instead of downloading one.
LOCAL_CONTRACT=$(jq -r '.contract_file // empty' "$CONFIG_JSON_FILE")

if [ -n "$LOCAL_CONTRACT" ]; then
    CONTRACT_FILE="${SERVICE_DIR}/${LOCAL_CONTRACT}"
    if [ "$REFRESH_FLAG" = true ]; then
        if [ -z "$OPENAPI_PATH" ]; then
            echo "Error: -r needs openapi_path in $CONFIG_JSON_FILE"
            exit 1
        fi
        mkdir -p tmp
        if curl -fsSL "$OPENAPI_HOST$OPENAPI_PATH" > tmp/refresh.json && jq -e '.paths' tmp/refresh.json > /dev/null; then
            jq . tmp/refresh.json > "$CONTRACT_FILE"
            echo "Refreshed $CONTRACT_FILE from $OPENAPI_HOST$OPENAPI_PATH"
        else
            echo "Error: could not refresh the contract from $OPENAPI_HOST$OPENAPI_PATH; keeping the stored copy"
            exit 1
        fi
    fi
    if [ ! -f "$CONTRACT_FILE" ]; then
        echo "Error: contract file not found: $CONTRACT_FILE"
        exit 1
    fi
else
    mkdir -p tmp
    CONTRACT_FILE="tmp/openapi.json"
    if ! curl -fsSL "$OPENAPI_HOST$OPENAPI_PATH" > "$CONTRACT_FILE"; then
        echo "Error: could not download the OpenAPI contract from $OPENAPI_HOST$OPENAPI_PATH"
        exit 1
    fi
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

PATHS_FILE="${SERVICE_DIR}/paths.txt"
# Same restriction as skipPaths: `cats run` doesn't accept --paths.
if [ -f "$PATHS_FILE" ] && [ -z "$CATS_CUSTOM_FUZZER" ]; then
  ONLY_PATHS=$(grep -v '^[[:space:]]*#' "$PATHS_FILE" | tr '\n' ',' | tr -d '[:space:]' | sed -E 's/,+/,/g; s/^,//; s/,$//')
  if [ -n "$ONLY_PATHS" ]; then
    echo "Only fuzzing paths: $ONLY_PATHS"
    EXTRA_ARGS+=(--paths="$ONLY_PATHS")
  fi
fi

SKIP_FUZZERS_FILE="${SERVICE_DIR}/skipFuzzers.txt"
# Fuzzers this service never runs (same format as paths.txt). Combines with -n and --skipFuzzers on the command line.
if [ -f "$SKIP_FUZZERS_FILE" ] && [ -z "$CATS_CUSTOM_FUZZER" ]; then
  SKIP_FUZZERS=$(grep -v '^[[:space:]]*#' "$SKIP_FUZZERS_FILE" | tr '\n' ',' | tr -d '[:space:]' | sed -E 's/,+/,/g; s/^,//; s/,$//')
  if [ -n "$SKIP_FUZZERS" ]; then
    echo "Skipping fuzzers: $SKIP_FUZZERS"
    EXTRA_ARGS+=(--skipFuzzers="$SKIP_FUZZERS")
  fi
fi

if [ "$NEGATIVE_FLAG" = true ] && [ -z "$CATS_CUSTOM_FUZZER" ]; then
  echo "Negative tests only, skipping: $POSITIVE_FUZZERS"
  EXTRA_ARGS+=(--skipFuzzers="$POSITIVE_FUZZERS")
fi

if [ "$HEADER_FLAG" = true ] && [ "$TOKEN_FLAG" = false ] && grep -q 'auth_script' "${SERVICE_DIR}/headers.yaml" 2>/dev/null; then
  echo "Error: ${SERVICE_DIR}/headers.yaml uses auth_script; add -t so get_token.py fills the token"
  exit 1
fi

if [ "$TOKEN_FLAG" = true ]; then
  # Log in (or refresh) now so .env has a valid STOCK_USER_ID before CATS starts.
  if ! python3 get_token.py; then
    echo "Error: could not get a token; see the [get_token] message above (credentials: EMAIL / PASSWORD / PIN in .env)"
    exit 1
  fi
  # CATS only calls auth_refresh.sh every AUTH_REFRESH_SECONDS, so each call must leave a token that lasts
  # until the next one: refresh whenever less than (interval + 2 min) is left. Tokens live ~15 min.
  AUTH_REFRESH_SECONDS="${AUTH_REFRESH_SECONDS:-300}"
  export AUTH_MIN_VALID_SECONDS=$((AUTH_REFRESH_SECONDS + 120))
  EXTRA_ARGS+=(--authRefreshScript=./auth_refresh.sh --authRefreshInterval="$AUTH_REFRESH_SECONDS")
fi

CATS_CMD=(./bin/cats)
if [ -n "$CATS_CUSTOM_FUZZER" ]; then
  CATS_CMD+=(run "$CATS_CUSTOM_FUZZER")
fi

"${CATS_CMD[@]}" --contract="$CONTRACT_FILE" --server="$HOST" "${EXTRA_ARGS[@]}" "$@"
