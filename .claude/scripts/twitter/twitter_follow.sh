#!/bin/bash
# twitter_follow.sh - Follow a user on Twitter using API v2 with OAuth 1.0a
# Usage: ./twitter_follow.sh <target_user_id>

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load credentials from MCP config or environment
API_KEY="${API_KEY:?API_KEY not set}"
API_SECRET="${API_SECRET_KEY:?API_SECRET_KEY not set}"
ACCESS_TOKEN="${ACCESS_TOKEN:-${TWITTER_ACCESS_TOKEN}}"
ACCESS_TOKEN_SECRET="${ACCESS_TOKEN_SECRET:?ACCESS_TOKEN_SECRET not set}"

# Our user ID (the creator's account)
MY_USER_ID="${TWITTER_USER_ID}"

TARGET_USER_ID="$1"

if [ -z "$TARGET_USER_ID" ]; then
    echo "Usage: $0 <target_user_id>" >&2
    echo "Example: $0 2728439146" >&2
    exit 1
fi

# API endpoint for following
URL="https://api.twitter.com/2/users/${MY_USER_ID}/following"

# Generate OAuth header (POST with JSON body - params empty for signature)
AUTH_HEADER=$(python3 "$SCRIPT_DIR/oauth1_sign.py" \
    "POST" \
    "$URL" \
    '{}' \
    "$API_KEY" \
    "$API_SECRET" \
    "$ACCESS_TOKEN" \
    "$ACCESS_TOKEN_SECRET")

# Make the request
curl -s -X POST "$URL" \
    -H "Authorization: $AUTH_HEADER" \
    -H "Content-Type: application/json" \
    -d "{\"target_user_id\": \"$TARGET_USER_ID\"}"
