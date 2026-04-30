#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
source "$SCRIPT_DIR/config.sh"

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
  echo "❌ ERROR: 缺少 STOCK_API_KEY。"
  echo "推荐执行：mkdir -p ~/.config/stockearning && (umask 077; printf 'export STOCK_API_KEY=\"sk_your_api_key_here\"\\n' > ~/.config/stockearning/stockearning.env)"
  exit 1
fi

echo "🔍 Testing connection to StockEarning API..."
echo "Base URL: $STOCK_BASE_URL"
echo "----------------------------------------"

# 1. 测试基础连接 (假设有一个公开的健康检查端点)
echo "1️⃣ Testing server connectivity..."
curl -s -I "$STOCK_BASE_URL" | head -n 1
echo ""

# 2. 测试 API Key 权限 (尝试获取投资组合摘要，这是一个轻量级的认证接口)
echo "2️⃣ Testing API Key authentication (GET /api/analytics/summary)..."
HTTP_STATUS=$(curl -s -o response.json -w "%{http_code}" -H "X-API-Key: $STOCK_API_KEY" "$STOCK_BASE_URL/api/analytics/summary")

echo "HTTP Status Code: $HTTP_STATUS"

if [ "$HTTP_STATUS" -eq 200 ]; then
    echo "✅ SUCCESS: API Key is valid and working!"
    echo "Response preview:"
    cat response.json | jq . 2>/dev/null || cat response.json
else
    echo "❌ ERROR: Failed to authenticate or access the endpoint."
    echo "Response body:"
    cat response.json
fi

# 清理临时文件
rm -f response.json
echo ""
echo "----------------------------------------"
