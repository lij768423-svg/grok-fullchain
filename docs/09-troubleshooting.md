# 故障表

| 现象 | 先查 |
| --- | --- |
| 面板起不来 | Python、venv、8787 占用、`.env.monitor` 是否被 source |
| `POST /api/start` 401 | 没带 Bearer token，或 token 与 `.env.monitor` 不一致 |
| start 说 already running | 先 stop；`pgrep -af monitor.py` / `run_until` |
| Camoufox 秒退 | `camoufox fetch`、缺系统库、无 xvfb |
| 验证码一直空 | 邮箱 Key、Outlook RT 是否失效、代理能否访问邮箱 API |
| Turnstile / Just a moment | 出口质量、换一条 sticky |
| 有 SSO 无 xai json | 风控早停（看 `sso_risk_rejected.txt`）；或目录写权限 |
| botFlag / policy deny | 换住宅出口，不要对同一 SSO 死磕 OAuth |
| Grok2API 没有新号 | 没跑转换脚本；或 email 已存在被跳过；或 admin 登录失败 |
| import 200 但 MISSING | search 大小写 / provider 不是 grok_build |
| 连通测试是机房 IP | listener 没走到住宅，或测到了 relay |
| TPS 几千假流式 | 缓冲爆发；提高 `hard_tps` 或看 `min_generation_ms` |
| 全部节点被隔离 | `min_healthy_nodes`；先停 Guard 主动探测再排 |
| 注册把现网 1024 流量打爆 | 注册还在用使用侧端口；把面板池改到独立 listener |
| 装完只有一个节点 | AI 没按家宽条数拆；重跑 `from_residential.py`，禁止 `res-01` 交差 |
| Docker 节点不通 | 容器里的 `127.0.0.1` 不是宿主机；host network 或 `host.docker.internal` |

落地：  
https://github.com/lij768423-svg/grok2api-egress-enhancements/blob/main/docs/AI_GROK2API_INSTALL.md
