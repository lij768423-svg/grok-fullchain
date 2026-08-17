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

## CPA + 插件

```bash
docker ps --format '{{.Names}} {{.Status}}' | grep -i cpa || true
ls -l ~/grok-stack/cpa/plugins/grok2api-egress.so
test -d ~/grok-stack/cpa/plugin-data/egress-guard
test -d ~/grok-stack/cpa/auths
```

管理台：插件已注册；有「出口守护」菜单。

## 出口

```bash
curl -s --max-time 20 --proxy http://127.0.0.1:PROXY_PORT https://api.ipify.org
# 应返回一个公网 IP
```

面板代理池对该 URL 探活为 healthy。

## 单号（用户材料齐了才做）

1. workers=1，再跑 N=1，启动  
2. 5–15 分钟内日志出现 SSO / CPA 写文件  
3. `ls ~/grok-stack/cpa/auths/xai-*.json` 至少 1 个  
4. 守护里该号 `proxy_url` 非空  
5. CPA 发一条最短 chat，有非空回复  

失败不要加 worker，先看 [09-troubleshooting.md](09-troubleshooting.md)。
