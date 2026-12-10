#!/bin/bash

# Runs the custom security fuzzer (fuzzers/security/default.yml) against a collection.
# Usage: ./run_security.sh [-h] [-d] <ENV> <service> [additional cats parameters]
# Takes the same flags as run.sh, so headers, reference data and skipPaths.txt all apply.

cd "$(dirname "$0")" || exit 1

CATS_CUSTOM_FUZZER="fuzzers/security/default.yml" exec ./run.sh "$@"
