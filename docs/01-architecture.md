# 架构

## 两层，不要混

| 层 | 进程 | 职责 |
| --- | --- | --- |
| **生产账号** | `grok-register-panel` 的 Camoufox worker | 打开 xAI 注册页、收 OTP、过 Turnstile、拿 SSO、换 OAuth、写 `xai-*.json` |
| **使用账号** | CLIProxyAPI + `grok2api-egress.so` | 用已有 token 调 Grok；按出口质量隔离 / 迁号 |

可选第三层：[Grok2API](https://github.com/lij768423-svg/grok2api) 管理多账号 Build/Web/Console。一键默认 **只装 CPA + 插件**，因为守护插件是纯 CPA 原生、零 Grok2API 运行时依赖。

## 数据怎么流

```text
[邮箱 provider] --OTP--> [worker 浏览器]
                              |
                         SSO cookie
                              |
                    ensure_sso 风控检查
                     botFlag / policy
                              |
                    Device Flow / OAuth
                              |
                    cpa_auth/xai-email.json
                              |
                              +--> CPA auths 目录（同一路径或同步）
                              +--> grok2api_auth/g2a-email.json（可选）
                              |
                         CPA 调度
                              |
                    auth.proxy_url = 某节点
                              |
                    Guard 看 Usage TPS / 主动探针
                              |
                    坏节点 quarantine → migrate 账号
```

## 出口怎么分层

详见 [06-egress-and-mihomo.md](06-egress-and-mihomo.md)。原则：

1. 供应商凭据只存在 Mihomo（或用户自己的代理客户端）里。  
2. 注册机和应用只看到 `http://127.0.0.1:PORT`。  
3. **每个 sticky 会话一个 listener**。  
4. 注册出口和使用出口可以同供应商，但应使用 **不同 session / 不同端口**，避免抢同一 sticky。  
5. Guard 只根据质量信号摘流，不负责去供应商后台改套餐。

名字不等于供应商。生产环境里曾经出现过节点名叫 `kookeey`、实际 `server: us.1024proxy.io` 的情况。AI 必须以 **配置里的 server 主机名** 为准，不能看 display name。

## 进程与端口（一键默认）

| 进程 | 端口 | 绑定 |
| --- | --- | --- |
| 注册面板 `webui/monitor.py` | 8787 | `127.0.0.1` |
| CPA | 8317（管理，以镜像为准） | `127.0.0.1` |
| 用户 Mihomo / 其它代理 | 自定，例如 7890 / 8201+ | `127.0.0.1` |

## 关键文件

| 路径（相对安装根） | 内容 |
| --- | --- |
| `grok-register-panel/config.json` | 邮箱、CPA 目录、默认代理 |
| `grok-register-panel/log/proxy_pool.json` | 面板代理池（0600） |
| `grok-register-panel/.env.monitor` | `MONITOR_TOKEN` |
| `grok-register-panel/cpa_auth/xai-*.json` | 注册产物 |
| `cpa/plugins/grok2api-egress.so` | 守护插件 |
| `cpa/plugin-data/egress-guard/state.json` | 节点 / 策略 / 事件 |
| `cpa/auths/` | CPA 读取的同一批 xai json |

## 和现网 Grok2API 的关系

若用户已经有 Grok2API + Quality Guard sidecar，那是 **另一条使用路径**。不要在一键脚本里重启、改写用户的 `docker-compose.yml`。需要对接时：把面板的 `grok2api_auth_dir` 指过去，或按 [egress 仓库 AI_USAGE_GUIDE](https://github.com/lij768423-svg/grok2api-egress-enhancements/blob/main/cpa-plugin/AI_USAGE_GUIDE.md) 手工对齐节点。
