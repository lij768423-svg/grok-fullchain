# 架构

## 两层

| 层 | 进程 | 职责 |
| --- | --- | --- |
| **生产账号** | `grok-register-panel` | 注册、OTP、SSO、OAuth、写出 json |
| **使用账号** | **Grok2API** + Quality Guard | 导入 `grok_build`、调度、出口质量 |

面板目录 `cpa_auth/` 只是落盘名。使用端不要走 CPA。  
家宽：每条 sticky 一个 Mihomo listener + 一个 Grok2API 节点。脚本 `from_residential.py`。

## 数据流

```text
[邮箱] --OTP--> [Camoufox worker + 固定出口]
                      │
                 SSO + 风控
                      │
                 OAuth tokens
                      │
         xai-*.json / g2a-*.json
                      │
         import_to_grok2api.py
                      │
              grok_build 账号
                      │
         Grok2API + egress 节点
                      │
              Quality Guard
```

## 端口（示例）

| 进程 | 端口 |
| --- | --- |
| 注册面板 | 127.0.0.1:8787 |
| Grok2API | 127.0.0.1:8181（以用户 compose 为准） |
| 注册用 Mihomo | 例如 8201+ |
| 使用用 Mihomo | 另一组，例如用户现网 8001+ |

## 关键文件

| 路径 | 内容 |
| --- | --- |
| `grok-register-panel/config.json` | 邮箱、默认代理 |
| `grok-register-panel/cpa_auth/xai-*.json` | 转换脚本输入 |
| `grok-register-panel/grok2api_auth/g2a-*.json` | 转换脚本输入 |
| Grok2API `admin-password.txt` | 导入登录 |
| Grok2API `config.yaml` `qualityGuard` | 守护 |
