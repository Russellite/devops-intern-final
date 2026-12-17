#!/usr/bin/env bash
set -euo pipefail

URL="${1:-http://localhost:8080}"

if ! HTTP_STATUS=$(curl \
    --silent \
    --output /dev/null \
    --write-out "%{http_code}" \
    --connect-timeout 5 \
    --max-time 10 \
    "$URL"); then
    echo "FAIL: Unable to connect to ${URL}" >&2
    exit 2
fi

if [[ "$HTTP_STATUS" == "200" ]]; then
    echo "OK: ${URL} returned HTTP ${HTTP_STATUS}"
    exit 0
fi

echo "FAIL: ${URL} returned HTTP ${HTTP_STATUS} (expected 200)" >&2
exit 1
