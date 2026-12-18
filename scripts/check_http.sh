#!/usr/bin/env bash
set -euo pipefail
base="${1:-http://localhost:3000}"
echo "Testing $base"
for endpoint in records emptyRecords glossary medicines; do
  curl --fail --silent --show-error --output /dev/null --write-out "GET /$endpoint => HTTP %{http_code}\n" "$base/$endpoint"
done
code="$(curl --silent --output /dev/null --write-out '%{http_code}' "$base/intentionallyMissingRecords")"
[ "$code" = '404' ] || { echo "Expected deliberate 404; got $code"; exit 1; }
echo "GET /intentionallyMissingRecords => HTTP 404 (intentional error demo)"
