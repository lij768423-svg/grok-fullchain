# 用户将得到什么

## 1. 注册控制台

`http://127.0.0.1:8787`  
Token 在 `~/grok-stack/grok-register-panel/.env.monitor`。

能：开任务、再跑 N、代理池、邮箱、SSO 风控、BFS。

截图：https://github.com/lij768423-svg/grok-register-panel#界面预览

## 2. 注册产物（还不能直接当「使用」）

- `cpa_auth/xai-<email>.json`  
- 可选 `grok2api_auth/g2a-<email>.json`  

要进 Grok2API，必须让 AI 跑转换脚本。

## 3. Grok2API（使用）

管理端（常见 `:8181`）：账号列表、egress 节点、`/quality-guard`。  
导入后的号类型是 **grok_build**，enabled，挂在住宅节点上。

客户端打 Grok2API，不打 CPA。

## 4. 你只要交家宽

全部 sticky 一行一条丢给 AI。AI 负责 Mihomo 分片、Grok2API 节点、Guard。  
邮箱是注册机的，可以后补。见 [03-what-ai-needs.md](03-what-ai-needs.md)。
