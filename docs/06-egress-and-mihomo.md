# 出口与 Mihomo

完整原则见：  
https://github.com/lij768423-svg/grok2api-egress-enhancements/blob/main/docs/RECOMMENDED_DEPLOYMENT.md

## 1. 分层

```text
供应商凭据（只在 Mihomo）
        ▼
每个 sticky 一个 mixed listener  127.0.0.1:82xx
        ▼
注册机代理池 / CPA 守护节点   只填这些 listener
```

应用层禁止直接写带用户名密码的供应商 URL（避免进 git、进面板截图）。

## 2. sticky vs 池

| | sticky 家宽 | 动态池 |
| --- | --- | --- |
| 同一 URL 出口 | 一段时间内不变 | 可能每条连接都变 |
| 应用节点 | fixed | pool |
| 适合 | 账号粘性、质量守护 | 容错、非粘性 |

不要把两者塞进同一个固定节点。

## 3. 注册 / 使用拆开

推荐：

| 用途 | listener 例子 | 上游 |
| --- | --- | --- |
| 注册 | 8201–8211 | 便宜家宽或独立 session |
| CPA 使用 | 另一组端口 | 质量更好的 session |

两边可以是同一家供应商，但 **session id / 端口必须分开**。  
曾经出现过显示名 `kookeey`、实际 `us.1024proxy.io`：以 yaml 里 `server:` 为准。

## 4. 最小 Mihomo 示意（占位符）

不要把这段当生产凭据。用你自己的 `server/username/password`。

```yaml
mixed-port: 8200
bind-address: 127.0.0.1
allow-lan: false
mode: rule
external-controller: 127.0.0.1:9129

proxies:
  - name: sticky-01
    type: socks5
    server: PROXY_HOST
    port: 3000
    username: PROXY_USER
    password: PROXY_PASS

listeners:
  - name: mixed-reg-01
    type: mixed
    port: 8201
    listen: 127.0.0.1
    proxy: sticky-01

rules:
  - MATCH,sticky-01
```

生成思路可参考 grok2api 侧的 `generate-kookeey-compat-1024-config.rb`（在用户自有 grok2api 部署里，不是一键必装）。

## 5. 验收出口

对每个 listener：

```bash
curl -s --proxy http://127.0.0.1:8201 https://api.ipify.org
```

记录 IP。连续 3 次应相同（sticky）或按预期变化（池）。  
再在守护插件里跑「连通测试」和「质量测试」。
