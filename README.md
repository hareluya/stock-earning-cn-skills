# StockEarning OpenClaw Plugin (AgentSkills)

<br />

通过安装这些技能，你的 AI 助手可以获得管理股票持仓、记录交易、查询A股行情的能力。

**核心优势：**

- **纯客户端实现**：完全基于 `curl` 和 HTTP REST API。
- **零依赖**：无需在本地运行任何 Python 环境或 MCP 服务器。
- **动态门控**：利用 `metadata.openclaw.requires.env` 确保只有在配置了 `STOCK_API_KEY` 时才激活。

这是一个专为 **OpenClaw** 生态设计的轻量级 HTTP 技能插件。本仓库严格遵循最新的 **AgentSkills 规范**。

## 🚀 快速安装

我们提供了一个一键安装脚本。在你的终端中，进入到你想使用 AI 的工作区根目录，然后运行：

```bash
# 假设你已经下载/克隆了本仓库
cd path/to/your/workspace
/path/to/stockearning-plugin/install.sh
```

*(这会自动将技能文件夹拷贝到你当前工作区的* *`./skills/`* *目录下，OpenClaw 会自动发现并加载它们)*

## 📦 手动安装 (通过 ClawHub 机制)

如果 OpenClaw 支持标准的 workspace skills 覆盖，你只需将本仓库的子文件夹复制到你工作区的 `skills/` 目录下：

```bash
mkdir -p ./skills/
cp -r stock-master ./skills/
cp -r market-data ./skills/
cp -r portfolio-assistant ./skills/
cp -r trade-execution ./skills/
```

## ⚙️ 配置与使用

### 1. 配置 API Key (仅需一次)

得益于全新的包装脚本，你不需要每次都在终端中 `export`。你只需要在本地终端中执行以下命令，将 API Key 永久保存到本地配置中：

```bash
mkdir -p ~/.config/stockearning
(umask 077; printf 'export STOCK_API_KEY="sk_your_api_key_here"\n' > ~/.config/stockearning/stockearning.env)
```

*(插件的执行脚本会自动从这个路径读取你的 API Key，保证了安全性与持久性)*

兼容说明：
- 仍兼容从 `~/.openclaw/stockearning.env` 加载（旧版本路径）
- 也会尝试从 `~/.config/openclaw/stockearning.env`、`~/.config/hermes/stockearning.env` 加载

### 2. 开始聊天

启动 OpenClaw，使用斜杠命令或直接对话：

```text
> /stock-earning 帮我查一下我在美股的持仓，看看苹果赚了多少钱？
```

## 📚 包含的指令模块

本插件包含 4 个独立的 AgentSkills，每个都拥有自己的文件夹和 `SKILL.md`：

| 技能名称                  | 功能                        | 目录                       |
| --------------------- | ------------------------- | ------------------------ |
| `stock-earning`       | **主入口**：包含所有核心功能，自动判断用户意图 | `./stock-master/`        |
| `portfolio-assistant` | 仅查询持仓、历史交易、总体收益摘要         | `./portfolio-assistant/` |
| `market-data`         | 仅查询全球12个市场的实时股价和股票搜索      | `./market-data/`         |
| `trade-execution`     | 仅用于记录新的买入或卖出交易            | `./trade-execution/`     |

## 注意事项

- Base URL 统一配置在 `config.sh` 的 `STOCK_BASE_URL` 变量中（默认 `https://www.mystockearning.cn`）。切换域名只需修改该文件，也可通过环境变量 `STOCK_BASE_URL` 覆盖。
- 根据安全规范，API Key 仅存在于进程环境中，不会被写入日志或提示词。
