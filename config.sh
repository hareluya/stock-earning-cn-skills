#!/bin/bash

# ==========================================
# StockEarning Skills 统一配置
# 修改此文件即可切换所有技能的 Base URL
# ==========================================

# API 服务地址 — 切换域名时只需改这一行
STOCK_BASE_URL="${STOCK_BASE_URL:-https://www.mystockearning.cn}"
STOCKEARNING_ENV_FILE="${STOCKEARNING_ENV_FILE:-$HOME/.config/stockearning/stockearning.env}"
