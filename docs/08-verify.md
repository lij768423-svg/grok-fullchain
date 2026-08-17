# 验收清单

AI 每条都要实际跑命令，不要只看启动没报错。

## 面板

```bash
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8787/
# 期望 200

curl -s -o /dev/null -w '%{http_code}\n' \
  -X POST http://127.0.0.1:8787/api/start \
  -H 'Content-Type: application/json' -d '{}'
# 期望 401（没带 MONITOR_TOKEN）
```

浏览器打开面板，token 能登录，代理池 / 邮箱页能打开。

## 注册机目录

```bash
test -x ~/grok-stack/grok-register-panel/.venv/bin/python
test -f ~/grok-stack/grok-register-panel/config.json
stat -c '%a' ~/grok-stack/grok-register-panel/config.json   # 600
```

## Grok2API

```bash
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8181/
# 或用户提供的 URL。管理端应能登录。
```

转换脚本 dry-run 能扫到注册目录。导入后管理端搜得到 email，`provider=grok_build`，`enabled=true`。

## 出口

```bash
curl -s --max-time 20 --proxy http://127.0.0.1:PROXY_PORT https://api.ipify.org
# 应返回一个公网 IP
```

面板代理池对该 URL 探活为 healthy。

## 单号（用户材料齐了才做）

1. workers=1，再跑 N=1，启动  
2. 5–15 分钟内日志出现 SSO / 写出 xai json  
3. `ls ~/grok-stack/grok-register-panel/cpa_auth/xai-*.json` 至少 1 个  
4. `import_to_grok2api.py` 导入成功  
5. Grok2API 发一条最短 chat，有非空回复  

失败不要加 worker，先看 [09-troubleshooting.md](09-troubleshooting.md)。
