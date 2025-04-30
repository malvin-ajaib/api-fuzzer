#!/bin/bash

split_swagger_url() {
  local url="$1"
  local __host_var="$2"
  local __docs_var="$3"
  local origin path host docs

  if [[ ! "$url" =~ ^https?://[^/]+(/.*)?$ ]]; then
    echo "❌ Invalid URL format: $url"
    return 1
  fi

  origin=$(echo "$url" | sed -E 's#(https?://[^/]+).*#\1#')

  path=$(echo "$url" | sed -E "s#$origin/##")
  path=$(echo "$path" | sed 's#^/*##')

  if [[ "$path" == api/* ]]; then
    host="$origin/api/"
    docs="${path#api/}"
  elif [[ "$path" == swagger-ui/* ]]; then
    host="$origin/"
    docs="$path"
  else
    echo "❌ Unsupported Swagger path format in URL: $url" >&2
    return 1
  fi

  eval "$__host_var=\"$host\""
  eval "$__docs_var=\"$docs\""

  return 0
}

if [ "$#" -lt 1 ]; then
    echo "Usage: $0 <service_openapi_path> [additional cats parameters]"
    exit 1
fi

SERVICE=$(echo "$1" | tr '[:upper:]' '[:lower:]')
shift 1

mkdir -p tmp

CONTRACT_FILE="tmp/openapi.json"

curl -sSL "$SERVICE" > "$CONTRACT_FILE"

if split_swagger_url "$SERVICE" HOST DOC_PATH; then
    echo "✅ Successfully URL: $HOST, fuzzing now..."
    ./bin/cats --contract="$CONTRACT_FILE" --server="$HOST" "$@"
else
  echo "❌ Failed to parse Swagger URL: $SERVICE"
  exit 1
fi