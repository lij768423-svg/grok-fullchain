# 故障表

| 现象 | 先查 |
| --- | --- |
| 面板起不来 | Python、venv、8787 占用、`.env.monitor` 是否被 source |
| `POST /api/start` 401 | 没带 Bearer token，或 token 与 `.env.monitor` 不一致 |
| start 说 already running | 先 stop；`pgrep -af monitor.py` / `run_until` |
| Camoufox 秒退 | `camoufox fetch`、缺系统库、无 xvfb |
| 验证码一直空 | 邮箱 Key、Outlook RT 是否失效、代理能否访问邮箱 API |
| Turnstile / Just a moment | 出口质量、换一条 sticky |
| 有 SSO 无 xai json | 风控早停（看 `sso_risk_rejected.txt`）；或 CPA 目录写权限 |
| botFlag / policy deny | 换住宅出口，不要对同一 SSO 死磕 OAuth |
| CPA 看不见新号 | `cpa_auth_dir` 和 CPA `auths` 不是同一路径 |
| 插件「未生效」 | `.so` 架构/libc；升级到 1.0.8+；全局插件开关 |
| 连通测试是机房 IP | listener 没走到住宅，或测到了 relay |
| TPS 几千假流式 | 缓冲爆发；提高 `hard_tps` 或看 `min_generation_ms` |
| 全部节点被隔离 | `min_healthy_nodes`；先停 Guard 主动探测再排 |
| 注册把现网 1024 流量打爆 | 注册还在用使用侧端口；把面板池改到独立 listener |

更细的插件运维：  
https://github.com/lij768423-svg/grok2api-egress-enhancements/blob/main/cpa-plugin/AI_USAGE_GUIDE.md
