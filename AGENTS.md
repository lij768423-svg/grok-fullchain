# AGENTS.md — 给部署 AI 的硬性说明书

你正在部署 **lij768423-svg/grok-fullchain**。  
**使用端是 Grok2API + Quality Guard，不是 CPA。**  
用户只需要把全部家宽丢给你。装完要接近 lab：每条 sticky 一个节点，Guard 打开。

落地规范（先读完再动手）：  
https://github.com/lij768423-svg/grok2api-egress-enhancements/blob/main/docs/AI_GROK2API_INSTALL.md

## 0. 交付

1. Mihomo：用户贴了 N 条家宽 → N 个 listener  
2. Grok2API（`lij768423-svg/grok2api`）管理端能登录  
3. 每个使用侧 listener 一个 `grok_build` 固定节点（`proxyPool=false`）  
4. Quality Guard sidecar 在跑（`/quality-guard`）  
5. 有邮箱才装注册机，并把 `xai-*.json` 用 `deploy/import_to_grok2api.py` 导入  

不要把用户带去装 CLIProxyAPI，除非他点名只要 CPA。

## 1. 先问什么

不要丢 A/B/C 长问卷。先要：

```text
1. Linux + Docker，装到 ~/grok-stack（新目录）？
2. 把全部家宽 sticky 一行一条贴过来（不是只贴一条）。
```

家宽格式见 egress 仓 `scripts/from_residential.py`。  
只贴 1 条但口称「买了好多」：停，让他把 sid / 每一行补全。

邮箱、admin 密码文件可以后补。没有邮箱也可以先把出口 + Guard 拉起来。

## 2. 禁止

- 不要装 CPA 插件当主路径  
- 不要只开一个 `res-01` 交差  
- 不要把多条 sticky 合成一个住宅池节点  
- 不要在 bridge 容器里填 `http://127.0.0.1:端口`  
- 不要改用户已经在跑的 Grok2API / Mihomo  
- 不要把代理 URL / token / 密码打到聊天  
- 不要导入 `bfs=true` 的号  
- 不要把注册机代理池指到使用侧 listener  

## 3. 顺序

```text
A. 读本文 + AI_GROK2API_INSTALL.md
B. 家宽写入 ~/grok-stack/residential.dump（0600）
C. python3 .../scripts/from_residential.py  → egress-gen/
D. 用生成的 mihomo.yaml 起新 Mihomo；每个口测 3 次 IP
E. clone lij768423-svg/grok2api，按 guard.json 写 qualityGuard，--profile quality-guard up
F. 为每个使用侧 listener 建 Grok2API 节点
G. 用户给了邮箱再装注册机；import_to_grok2api.py 挂到全部使用侧节点
H. docs/08 验收
```

使用侧 ≥3：`failClosed=true`，`softTPS=200`，`RANK_DRY_RUN=true`。  
使用侧 &lt;3：可以开起来，但汇报必须写「不像 lab」。

## 4. 转换规则（有号才做）

输入：`cpa_auth/xai-*.json` / `grok2api_auth/g2a-*.json`（目录名是历史遗留）。  
输出：`provider=grok_build`，enable，assign 到**全部**使用侧节点。  
接口和字段见 [docs/05-grok2api.md](docs/05-grok2api.md)。不要手写残缺 JSON。

## 5. 克隆地址

```text
https://github.com/lij768423-svg/grok-fullchain.git
https://github.com/lij768423-svg/grok-register-panel.git
https://github.com/lij768423-svg/grok2api.git
https://github.com/lij768423-svg/grok2api-egress-enhancements.git
```

## 6. 汇报

| 项 | 值 |
| --- | --- |
| Grok2API | URL |
| Guard | 开/关；failClosed；softTPS |
| 家宽 | 贴了 N → 使用 x + 注册 y |
| 出口 IP | 端口 → IP；重复的标出来 |
| 像不像 lab | 使用侧≥3 且 Guard 按文档打开 = 接近 |
| Rank | dry-run / 已实迁 |
| 还缺 | 一项一行 |
