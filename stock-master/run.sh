#!/bin/bash

# ==========================================
# StockEarning API Wrapper Script
# Handles API Key persistence and cURL requests
# ==========================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
source "$SCRIPT_DIR/../config.sh"

get_file_perm() {
    local file="$1"
    local perm=""
    if stat -f "%Lp" "$file" >/dev/null 2>&1; then
        perm="$(stat -f "%Lp" "$file" 2>/dev/null || true)"
    elif stat -c "%a" "$file" >/dev/null 2>&1; then
        perm="$(stat -c "%a" "$file" 2>/dev/null || true)"
    fi
    echo "$perm"
}

try_load_env_file() {
    local file="$1"
    [ -f "$file" ] || return 1
    local perm
    perm="$(get_file_perm "$file")"
    if [ -n "$perm" ] && [ "$perm" != "600" ] && [ "$perm" != "400" ]; then
        echo "⚠️ WARNING: API Key 文件权限不是 600/400（当前: $perm）。建议执行: chmod 600 \"$file\""
    fi
    source "$file"
    return 0
}

if [ -z "$STOCK_API_KEY" ]; then
    CANDIDATES=(
        "$STOCKEARNING_ENV_FILE"
        "$HOME/.openclaw/stockearning.env"
        "$HOME/.config/openclaw/stockearning.env"
        "$HOME/.config/hermes/stockearning.env"
        "$HOME/.hermes/stockearning.env"
    )
    for f in "${CANDIDATES[@]}"; do
        if try_load_env_file "$f"; then
            break
        fi
    done
fi

if [ -z "$STOCK_API_KEY" ]; then
    echo "⚠️ ERROR: STOCK_API_KEY is missing."
    echo "请使用以下任一方式设置 API Key："
    echo ""
    echo "方式 1（推荐，安全持久化，OpenClaw/Hermes 通用）："
    echo "mkdir -p ~/.config/stockearning && (umask 077; printf 'export STOCK_API_KEY=\"sk_your_api_key_here\"\\n' > ~/.config/stockearning/stockearning.env)"
    echo ""
    echo "方式 2（仅当前会话）："
    echo "export STOCK_API_KEY=\"sk_your_api_key_here\""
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
