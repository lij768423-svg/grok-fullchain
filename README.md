<div align="center">

# Grok Fullchain

**注册机 + 出口守护插件** 的全链路开源部署说明书。

给 **人** 看：装完你得到什么、点哪里。  
给 **AI** 看：需要哪些材料、按什么顺序落地、怎样验收。  
目标：对方模型读完本仓库后，能在一台 Linux 机器上把栈拉起来。

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Register Panel](https://img.shields.io/badge/register-grok--register--panel-3776AB.svg)](https://github.com/lij768423-svg/grok-register-panel)
[![Egress Guard](https://img.shields.io/badge/guard-grok2api--egress-6f42c1.svg)](https://github.com/lij768423-svg/grok2api-egress-enhancements)

</div>

---

> 仅供自有环境研究、联调与学习。遵守 xAI / 邮箱 / 代理服务商条款和当地法律。本仓库不提供任何账号、代理或密钥。

## 30 秒结论

| 你是 | 先读 |
| --- | --- |
| 人类用户 | 下面「你将得到什么」→ [docs/02-what-you-get.md](docs/02-what-you-get.md) → `deploy/one-click.sh` |
| 部署用 AI / Agent | **必须先读** [AGENTS.md](AGENTS.md) → [docs/03-what-ai-needs.md](docs/03-what-ai-needs.md) → 再执行脚本 |
| 只关心架构 | [docs/01-architecture.md](docs/01-architecture.md) |

一键（Linux x86_64 / arm64）：

```bash
git clone https://github.com/lij768423-svg/grok-fullchain.git
cd grok-fullchain
chmod +x deploy/one-click.sh
./deploy/one-click.sh
```

脚本会克隆注册机和守护插件、装 Python 面板、拉起 CPA + 安装 `grok2api-egress` 插件。  
**它不会**帮你买代理、不会帮你填邮箱 Key、不会自动对公网暴露端口。

---

## 你将得到什么

装完并填好自己的邮箱 / 代理之后，本机出现两条可点的服务：

| 服务 | 默认地址 | 你能做什么 |
| --- | --- | --- |
| **注册机 Live 面板** | `http://127.0.0.1:8787` | 开任务、设并发、再跑 N、看成功率、管代理池 / 邮箱、SSO 风控、BFS |
| **CPA + 出口守护** | `http://127.0.0.1:8317` 管理口（以官方 CPA 为准） | 用注册产出的 `xai-*.json` 调 Grok；左侧菜单 **出口守护**：节点、绑号、隔离、迁号 |

磁盘上还会有：

```text
~/grok-stack/
├── grok-register-panel/     # 注册机
│   ├── cpa_auth/xai-*.json  # 注册成功后的 CPA 凭证
│   └── grok2api_auth/       # 可选 Grok2API 风格凭证
└── cpa/
    ├── plugins/grok2api-egress.so
    ├── plugin-data/egress-guard/state.json
    └── auths/               # 可与面板 cpa_auth 做成同一目录
```

更细的「页面在哪、文件是哪、成功长什么样」见 [docs/02-what-you-get.md](docs/02-what-you-get.md)。

---

## 全链路（从注册到使用）

```text
邮箱 OTP（Outlook RT / CF 临时邮 / DuckMail …）
        │
        ▼
Camoufox 注册机  ──HTTP 代理──►  本地 Mihomo mixed 口 ──► 住宅出口
        │
        ├─ SSO cookie
        ├─ 风控早停（botFlagSource / policy=deny）
        ├─ Device / OAuth
        └─ 写出 cpa_auth/xai-<email>.json
                │
                ▼
        CLIProxyAPI (CPA)
                │  账号 proxy_url 粘在出口节点上
                ▼
        grok2api-egress 守护插件
                │  被动 TPS + 主动探针
                ├─ 坏出口隔离
                └─ 账号迁到健康节点
                │
                ▼
        你的客户端 / 网关  →  Grok Build
```

逐步说明：[docs/07-account-lifecycle.md](docs/07-account-lifecycle.md)。

---

## 项目地图（全部开源，AI 按链接拉代码）

| 仓库 | 角色 | 许可证 |
| --- | --- | --- |
| **本仓库** [lij768423-svg/grok-fullchain](https://github.com/lij768423-svg/grok-fullchain) | 全链路文档 + 一键编排 | MIT |
| [lij768423-svg/grok-register-panel](https://github.com/lij768423-svg/grok-register-panel) | 注册机 + Live 面板（Camoufox） | MIT |
| [AaronL725/grok-register](https://github.com/AaronL725/grok-register) | 上游注册核心（面板基于它） | MIT |
| [lij768423-svg/grok-register](https://github.com/lij768423-svg/grok-register) | 另一套注册工具（home-serve 风格） | MIT |
| [lij768423-svg/grok2api-egress-enhancements](https://github.com/lij768423-svg/grok2api-egress-enhancements) | 出口质量守护补丁 + **CPA 原生插件** | MIT |
| [lij768423-svg/grok2api](https://github.com/lij768423-svg/grok2api) | Grok2API 可运行 fork（可选，不是一键默认） | 上游许可 |
| [chenyme/grok2api](https://github.com/chenyme/grok2api) | Grok2API 上游 | 上游许可 |
| [router-for-me/CLIProxyAPI](https://github.com/router-for-me/CLIProxyAPI) | CPA 宿主，加载守护插件 | 上游许可 |
| [camoufox.com](https://camoufox.com/) | 注册用反检测浏览器 | 上游许可 |

插件 Release（AI 应下载这个，不要从源码现场交叉编译除非必要）：

- https://github.com/lij768423-svg/grok2api-egress-enhancements/releases/tag/v1.0.9
- `grok2api-egress_1.0.9_linux_amd64.zip` / `_linux_arm64.zip`

---

## 一键脚本会做什么 / 不会做什么

**会做**

1. 检查 Linux、Python 3.10+、Docker（CPA 部分）、基础包  
2. 克隆 `grok-register-panel` 到 `~/grok-stack/grok-register-panel`  
3. 建 venv、装依赖、`camoufox fetch`  
4. 生成 `config.json` + `.env.monitor`（随机 `MONITOR_TOKEN`）  
5. 克隆 `grok2api-egress-enhancements`  
6. 下载插件 `.so`，用 compose 起 CPA 并挂上插件与 `auths` 目录  
7. 打印面板地址、token 文件路径、下一步人工项  

**不会做**

- 填写真实代理 / 邮箱 Key  
- 开放 `0.0.0.0`  
- 改你现网已经在跑的 Grok2API / Mihomo  
- 启动注册任务（要你在面板里点「启动」）

---

## 文档目录

| 文档 | 给谁 |
| --- | --- |
| [AGENTS.md](AGENTS.md) | AI 总控：禁区、顺序、验收 |
| [docs/01-architecture.md](docs/01-architecture.md) | 组件与数据流 |
| [docs/02-what-you-get.md](docs/02-what-you-get.md) | 用户获得物 |
| [docs/03-what-ai-needs.md](docs/03-what-ai-needs.md) | AI 必须向用户要的材料 |
| [docs/04-register-panel.md](docs/04-register-panel.md) | 注册机细装 |
| [docs/05-cpa-guard.md](docs/05-cpa-guard.md) | CPA + 守护插件细装 |
| [docs/06-egress-and-mihomo.md](docs/06-egress-and-mihomo.md) | 出口分层（Mihomo / sticky） |
| [docs/07-account-lifecycle.md](docs/07-account-lifecycle.md) | 一号从注册到可调用 |
| [docs/08-verify.md](docs/08-verify.md) | 验收清单 |
| [docs/09-troubleshooting.md](docs/09-troubleshooting.md) | 故障表 |
| [deploy/README.md](deploy/README.md) | 脚本与 compose 说明 |

---

## 最小人工配置（脚本跑完后）

1. 把住宅代理写入面板「代理池」（`http://127.0.0.1:PORT` 或供应商 URL）。  
2. 在「邮箱服务」选 provider，填 Key / Outlook RT 库存。  
3. 打开 CPA 管理台，启用插件 `grok2api-egress`，在 **出口守护** 里导入与注册机相同的出口节点。  
4. 面板勾选 `cpa_auto_add`，`cpa_auth_dir` 指向 CPA 的 `auths`（一键默认已对齐）。  
5. 点启动。成功标志见 [docs/08-verify.md](docs/08-verify.md)。

---

## 声明

注册机、面板、守护插件均为研究 / 自有环境工具。使用者自行准备合法邮箱与代理，并遵守目标站点 ToS。  
本仓库只编排已经公开的 MIT / 上游项目，不附带任何可登录的第三方账号。
