#!/bin/bash

if ! command -v gcloud &> /dev/null; then
  echo "Gcloud CLI is not installed"
  exit 1
fi

if gcloud auth list --filter=status:ACTIVE --format="value(account)" > /dev/null; then
  upload_target="fuzzer-test/$(date +%Y-%m-%d-%H-%M-%S)/"
  gcloud storage cp -r '--cache-control=no-store' 'cats-report/*' gs://storage-ajaib-stg-platform-api-fuzzer-results/${upload_target} || { echo "Failed to upload: $?" ; true; }
  echo "Report is available at https://api-fuzzer-results.ajaib.tech/${upload_target}/index.html"
else
  echo "Gcloud is not authenticated, skipping upload..."
  exit 0
fi

exit 0

