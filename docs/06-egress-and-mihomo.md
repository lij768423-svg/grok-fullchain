# 出口与 Mihomo

**用户贴 N 条家宽，就开 N 个 listener。** 不要手写只有 `sticky-01` 的示例交差。

生成：

```bash
python3 ~/grok-stack/grok2api-egress-enhancements/scripts/from_residential.py \
  ~/grok-stack/residential.dump --out-dir ~/grok-stack/egress-gen
```

完整原则：  
https://github.com/lij768423-svg/grok2api-egress-enhancements/blob/main/docs/RECOMMENDED_DEPLOYMENT.md  
落地：  
https://github.com/lij768423-svg/grok2api-egress-enhancements/blob/main/docs/AI_GROK2API_INSTALL.md

## 1. 分层

```text
供应商凭据（只在 Mihomo）
        ▼
每个 sticky 一个 mixed listener  127.0.0.1:82xx
        ▼
注册机代理池 / Grok2API 使用侧节点   只填这些 listener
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
| 注册 | 8201+ | 脚本在 N≥4 时拆出 |
| Grok2API 使用 | 8301+ | 质量更好的 session；每条一个节点 |

两边可以是同一家供应商，但 **session id / 端口必须分开**。  
曾经出现过显示名 `kookeey`、实际 `us.1024proxy.io`：以 yaml 里 `server:` 为准。

## 4. 不要手写单节点示例

用 `from_residential.py` 的 `egress-gen/mihomo.yaml`。  
仓库里的单 `sticky-01` 片段只够冒烟，交付时必须和用户家宽条数一致。

## 5. 验收出口

对每个 listener：

```bash
curl -s --proxy http://127.0.0.1:8201 https://api.ipify.org
```

记录 IP。连续 3 次应相同（sticky）或按预期变化（池）。  
再在 Grok2API `/quality-guard` 对每个使用侧节点跑连通和质量测试。
