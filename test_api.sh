#!/bin/bash

API_KEY="sk_your_api_key_here"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
source "$SCRIPT_DIR/config.sh"

echo "🔍 Testing connection to StockEarning API..."
echo "API Key: ${API_KEY:0:10}...${API_KEY: -5}"
echo "Base URL: $STOCK_BASE_URL"
echo "----------------------------------------"

# 1. 测试基础连接 (假设有一个公开的健康检查端点)
echo "1️⃣ Testing server connectivity..."
curl -s -I "$STOCK_BASE_URL" | head -n 1
echo ""

# 2. 测试 API Key 权限 (尝试获取投资组合摘要，这是一个轻量级的认证接口)
echo "2️⃣ Testing API Key authentication (GET /api/analytics/summary)..."
HTTP_STATUS=$(curl -s -o response.json -w "%{http_code}" -H "X-API-Key: $API_KEY" "$STOCK_BASE_URL/api/analytics/summary")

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
