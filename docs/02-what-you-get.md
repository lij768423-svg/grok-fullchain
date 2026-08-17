# 用户将得到什么

本文给 **人** 看。装完打开这些东西即可。

## 1. 注册控制台

地址：`http://127.0.0.1:8787`（一键默认）

打开后先在页面填 `MONITOR_TOKEN`（在 `~/grok-stack/grok-register-panel/.env.monitor`）。

你能：

- 设 worker 数、再跑 N、风控暂停阈值  
- 点启动 / 停止  
- 看本批成功、失败、待恢复、CPA 增量  
- 导入代理、探活、冷却  
- 配邮箱服务、域名轮换  
- 扫 SSO 风控（`botFlagSource` / `policy=deny`）  
- 扫 BFS（JWT 里的 `bfs` claim）  
- 把失败 SSO 补录成 CPA  

界面截图在注册机仓库：  
https://github.com/lij768423-svg/grok-register-panel#界面预览

## 2. 每个成功账号落盘什么

`cpa_auth/xai-<email>.json` 大致包含：

- `email`
- `access_token` / `refresh_token` / `id_token`
- `type: xai`（给 CPA 认）
- 可选 `sso`、`bfs` 标记

同一账号还可以有 `grok2api_auth/g2a-<email>.json`（Grok 桌面/Grok2API 风格）。

**不要把这些文件发到聊天或提交 git。**

## 3. CPA 调用入口

CPA 起来后，用它的 OpenAI 兼容接口（具体 path 以 [CLIProxyAPI](https://github.com/router-for-me/CLIProxyAPI) 当前文档为准）指向本机。  
认证文件目录与注册机 `cpa_auth` 对齐后，新号会自动出现在 CPA 账号列表。

## 4. 出口守护

CPA 管理台 → 插件 `grok2api-egress` → 菜单 **出口守护**。

你能：

- 添加 / 批量导入出口节点（只填本地 `http://127.0.0.1:PORT`）  
- 一键把 xAI 账号均分到节点（Rebalance）  
- 看被动 TPS、主动探针、隔离倒计时  
- 坏出口自动把账号迁走  

插件说明：  
https://github.com/lij768423-svg/grok2api-egress-enhancements/blob/main/cpa-plugin/README.md

## 5. 你不会凭空得到的

- 住宅 IP、1024 / Kookeey 套餐  
- Hotmail / 临时邮 API  
- 已经注册好的 Grok 号  
- 公网 HTTPS 域名（要自己反代）

这些必须你自己准备，清单在 [03-what-ai-needs.md](03-what-ai-needs.md)。

## 6. 日常怎么用（人话）

1. 代理池是绿的。  
2. 邮箱能测通。  
3. 再跑 N = 你今天想要的数量。  
4. 启动。  
5. 等 `cpa_auth` 变多。  
6. 到守护页看节点是不是 healthy。  
7. 用 CPA 调模型。
