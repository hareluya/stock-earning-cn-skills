#!/bin/bash

# ==========================================
# StockEarning API Wrapper Script
# Handles API Key persistence and cURL requests
# ==========================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
source "$SCRIPT_DIR/../config.sh"

ENV_FILE="$HOME/.openclaw/stockearning.env"

# 1. Ensure API Key exists
if [ -f "$ENV_FILE" ]; then
    source "$ENV_FILE"
fi

if [ -z "$STOCK_API_KEY" ]; then
    echo "⚠️ ERROR: STOCK_API_KEY is missing."
    echo "Please set your API key by running the following command in your terminal:"
    echo "mkdir -p ~/.openclaw && echo 'export STOCK_API_KEY=\"sk_your_api_key\"' > ~/.openclaw/stockearning.env"
    echo "After setting it, ask me to try again."
    exit 1
fi

# 2. Parse arguments
API_PATH=$1
HTTP_METHOD=${2:-GET}
JSON_DATA=$3

if [ -z "$API_PATH" ]; then
    echo "Error: API_PATH is required."
    exit 1
fi

# 3. Execute request
if [ "$HTTP_METHOD" = "GET" ]; then
    curl -s -H "X-API-Key: $STOCK_API_KEY" "${STOCK_BASE_URL}${API_PATH}"
elif [ "$HTTP_METHOD" = "POST" ]; then
    curl -s -X POST -H "Content-Type: application/json" -H "X-API-Key: $STOCK_API_KEY" -d "$JSON_DATA" "${STOCK_BASE_URL}${API_PATH}"
else
    echo "Error: Unsupported HTTP method $HTTP_METHOD"
    exit 1
fi
