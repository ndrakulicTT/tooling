#!/usr/bin/env bash
set -euo pipefail

OWNER=":owner"
REPO=":repo"
RUN_ID="21042581188"

# Fetch full artifact metadata (pagination-aware)
PAGE=1
while :; do
  RESP=$(gh api "repos/${OWNER}/${REPO}/actions/runs/${RUN_ID}/artifacts?per_page=100&page=${PAGE}")
  COUNT=$(jq -r '.artifacts | length' <<<"$RESP")
  ((COUNT == 0)) && break

  jq -r '.artifacts[].name' <<<"$RESP" | grep '^test-log' | while read -r name; do
    echo "Downloading $name"
    mkdir -p "$name"
    gh run download "$RUN_ID" -n "$name" -D "$name" || echo "⚠️ Failed: $name"
  done

  ((PAGE++))
done
