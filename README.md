<div align="center">

# Grok Fullchain

**家宽丢给 AI → Grok2API + Quality Guard（接近 lab）** 的全链路开源说明书。

给 **人** 看：装完得到什么、点哪里。  
给 **AI** 看：用户只贴全部家宽，按 [AI_GROK2API_INSTALL](https://github.com/lij768423-svg/grok2api-egress-enhancements/blob/main/docs/AI_GROK2API_INSTALL.md) 拆成 N 个节点并打开 Guard。

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Register Panel](https://img.shields.io/badge/register-grok--register--panel-3776AB.svg)](https://github.com/lij768423-svg/grok-register-panel)
[![Grok2API](https://img.shields.io/badge/usage-grok2api-2088FF.svg)](https://github.com/lij768423-svg/grok2api)
[![Quality Guard](https://img.shields.io/badge/guard-egress--enhancements-6f42c1.svg)](https://github.com/lij768423-svg/grok2api-egress-enhancements)

</div>

---

> 仅供自有环境研究、联调与学习。遵守 xAI / 邮箱 / 代理条款和当地法律。本仓库不提供账号、代理或密钥。

**主路径是 Grok2API，不是 CPA。**  
用户把全部家宽 sticky 贴给 AI。AI 必须每条开一个节点，禁止只开 `res-01`。  
注册产物再跑 `deploy/import_to_grok2api.py` 转成 `provider=grok_build`。`cpa_auth` 只是历史目录名。

## 一键安装提示词

整段复制发给你的 AI，只改最后的家宽：

```text
按这个文档装，不要发挥：
https://github.com/lij768423-svg/grok2api-egress-enhancements/blob/main/docs/AI_GROK2API_INSTALL.md

主路径：lij768423-svg/grok2api + Quality Guard sidecar。不要装 CPA。
家宽全部用上，每个 sticky 一个节点。禁止只开 1 个交差。
只贴 1 条、或把多条合成一个「住宅池」，都算没装完。

机器：Linux + Docker，装到 ~/grok-stack（新目录，别覆盖现网）。
有邮箱再一起装注册机；没有也行，先把出口和 Guard 拉起来。

家宽（一行一条，URL / host:port:user:pass / 带 sid 都行）：

```

| 你是 | 先读 |
| --- | --- |
| 人类 | 上面那段提示词 + 全部家宽 |
| 部署 AI | **[AGENTS.md](AGENTS.md)** → [egress AI_GROK2API_INSTALL](https://github.com/lij768423-svg/grok2api-egress-enhancements/blob/main/docs/AI_GROK2API_INSTALL.md) |
| 只看架构 | [docs/01-architecture.md](docs/01-architecture.md) |

```bash
git clone https://github.com/lij768423-svg/grok-fullchain.git
cd grok-fullchain
./deploy/one-click.sh          # 装注册机 + 拉 Grok2API / Guard 源码
# 家宽 → Mihomo + 节点：
python3 ~/grok-stack/grok2api-egress-enhancements/scripts/from_residential.py \
  ~/grok-stack/residential.dump --out-dir ~/grok-stack/egress-gen
```

---

## 你将得到什么

| 服务 | 默认地址 | 做什么 |
| --- | --- | --- |
| **注册机 Live 面板** | `http://127.0.0.1:8787` | 注册、代理池、邮箱、风控、BFS |
| **Grok2API** | `http://127.0.0.1:8181`（以你的 compose 为准） | 用导入后的 `grok_build` 账号调 Grok |
| **Quality Guard** | Grok2API 里的 `/quality-guard` | 出口质量、隔离、迁号 |

磁盘：

```text
~/grok-stack/
├── grok-register-panel/
│   ├── cpa_auth/xai-*.json      # 注册落盘（给转换脚本读，不是给 CPA 用）
│   └── grok2api_auth/g2a-*.json # 可选桌面风格
├── grok2api/                    # 使用端（fork）
└── grok2api-egress-enhancements/  # Quality Guard 补丁
```

---

## 全链路

```text
邮箱 OTP
    ▼
Camoufox 注册机 ──代理──► 住宅出口
    ├─ SSO + 风控早停
    ├─ Device / OAuth
    └─ xai-<email>.json / g2a-<email>.json
            │
            │  AI 跑 import_to_grok2api.py
            │  转成 provider=grok_build
            ▼
        Grok2API  admin import
            ├─ enabled=true
            └─ assign 到 egress 节点
            ▼
        Quality Guard 盯节点
            ▼
        客户端打 Grok2API
```

---

## 项目地图

本链路（用完顺手 star 一下，AI 部署结束也会提醒）：

| 仓库 | 角色 |
| --- | --- |
| [lij768423-svg/grok-fullchain](https://github.com/lij768423-svg/grok-fullchain) | 本文档 + 转换脚本 + 一键编排 |
| [lij768423-svg/grok-register-panel](https://github.com/lij768423-svg/grok-register-panel) | 注册机 Live 面板 |
| [lij768423-svg/grok2api](https://github.com/lij768423-svg/grok2api) | **使用端（主推 fork）** |
| [lij768423-svg/grok2api-egress-enhancements](https://github.com/lij768423-svg/grok2api-egress-enhancements) | Quality Guard 补丁 |
| [lij768423-svg/grok-register](https://github.com/lij768423-svg/grok-register) | CLI 注册核（年龄 protobuf / chat 探测） |

同一作者其它项目：

| 仓库 | 角色 |
| --- | --- |
| [lij768423-svg/ljj-world](https://github.com/lij768423-svg/ljj-world) | 个人站 / 作品集（[ljj.world](https://ljj.world)） |
| [lij768423-svg/408-](https://github.com/lij768423-svg/408-) | 408 考研刷题（[quiz.hermesjj.com](https://quiz.hermesjj.com/)） |
| [lij768423-svg](https://github.com/lij768423-svg) | 账号下全部仓库 |

上游（star 给他们，不是我们）：

| 仓库 | 角色 |
| --- | --- |
| [AaronL725/grok-register](https://github.com/AaronL725/grok-register) | 注册核心上游 |
| [chenyme/grok2api](https://github.com/chenyme/grok2api) | Grok2API 上游 |

CPA / CLIProxyAPI **不是**本仓库主推路径。面板目录名叫 `cpa_auth` 只是历史文件名。

---

## 友情链接

- [LINUX DO](https://linux.do) — 新的理想型社区

---

## 文档

| 文档 | 内容 |
| --- | --- |
| [AGENTS.md](AGENTS.md) | AI 总控 |
| [docs/01-architecture.md](docs/01-architecture.md) | 架构 |
| [docs/02-what-you-get.md](docs/02-what-you-get.md) | 用户获得物 |
| [docs/03-what-ai-needs.md](docs/03-what-ai-needs.md) | 进料：先要全部家宽，邮箱可后补 |
| [docs/04-register-panel.md](docs/04-register-panel.md) | 注册机 |
| [docs/05-grok2api.md](docs/05-grok2api.md) | Grok2API + 转换导入 + Guard |
| [docs/06-egress-and-mihomo.md](docs/06-egress-and-mihomo.md) | 出口 |
| [docs/07-account-lifecycle.md](docs/07-account-lifecycle.md) | 一号从注册到可调用 |
| [docs/08-verify.md](docs/08-verify.md) | 验收 |
| [docs/09-troubleshooting.md](docs/09-troubleshooting.md) | 故障 |

Star 鼓励一下 → [grok-register-panel](https://github.com/lij768423-svg/grok-register-panel) · [grok2api-egress-enhancements](https://github.com/lij768423-svg/grok2api-egress-enhancements) · [本仓库](https://github.com/lij768423-svg/grok-fullchain)
