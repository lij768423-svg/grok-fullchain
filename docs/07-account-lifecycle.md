# 一个账号的一生

## 1. 领取邮箱

- 临时邮：provider API 创建地址  
- Outlook RT：从库存 pop 一条，用 refresh_token 读 Graph 收信  

## 2. 打开注册页

worker 向代理池租一条 **健康** 出口，整号不换。  
预检出口 IP / ASN，命中黑名单换下一条。

## 3. OTP + Turnstile + 资料

浏览器里填邮箱、验证码、姓名、生日。  
Turnstile 由 Camoufox / 页面流程处理（不要另写破解器）。

## 4. SSO

等到 `sso` cookie。  
立刻读 grok.com 账号态：

- `botFlagSource in (1,2)` 或 `policy=deny` → 写入隔离文件，**不**换 OAuth  
- 读不到字段 → 继续（不硬拦）

## 5. OAuth / Device Flow

用同一出口换 `access_token` + `refresh_token`。  
写：

- `cpa_auth/xai-<email>.json`  
- 可选 `grok2api_auth/g2a-<email>.json`

解码 JWT：出现 `bfs` key 则标记（与 botFlag 不是一回事）。

## 6. 转换进 Grok2API

AI 跑 `deploy/import_to_grok2api.py`：`xai-*.json` / `g2a-*.json` → `grok_build` → import → enable → assign 节点。

## 7. 使用

客户端打 **Grok2API**。请求走该账号绑定的 egress 节点。  
Quality Guard：

- 被动：Usage 里算 output TPS  
- 主动：固定 prompt，看标记 / 吞吐  
- hard → 立刻隔离并迁号  
- soft → 连续 N 次再隔离  
- `min_healthy_nodes` 防止全灭  

## 8. 人要盯的三个数

| 数 | 在哪看 | 健康 |
| --- | --- | --- |
| 注册 json 增量 | `ls cpa_auth/xai-*.json` | 随任务上升 |
| Grok2API 已导入 | 管理端 grok_build 列表 | 与转换脚本一致 |
| 节点 healthy | `/quality-guard` | ≥ min_healthy |
| 一次真实 chat | Grok2API | 有正常输出 |
