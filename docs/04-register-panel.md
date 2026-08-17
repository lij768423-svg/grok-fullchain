# 注册机细装

上游文档（以代码仓库为准，冲突时听仓库）：

- https://github.com/lij768423-svg/grok-register-panel
- https://github.com/lij768423-svg/grok-register-panel/blob/main/DEPLOYMENT.md
- 上游核心 https://github.com/AaronL725/grok-register

## 1. 依赖

```bash
sudo apt-get update
sudo apt-get install -y python3 python3-venv python3-pip xvfb \
  libgtk-3-0 libasound2t64 || sudo apt-get install -y libasound2
```

Camoufox 还需要一套浏览器运行库。若 `camoufox fetch` 报缺 so，按报错补包。

## 2. 安装

```bash
mkdir -p "$HOME/grok-stack"
cd "$HOME/grok-stack"
git clone https://github.com/lij768423-svg/grok-register-panel.git
cd grok-register-panel

python3 -m venv .venv
.venv/bin/python -m pip install -U pip
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/python -m camoufox fetch
```

## 3. 配置

```bash
cp config.example.json config.json
chmod 600 config.json
```

一键脚本会写好这些字段（路径按安装根替换）：

```json
{
  "cpa_auto_add": true,
  "cpa_token_mode": "device_protocol",
  "cpa_auth_dir": "/home/YOU/grok-stack/cpa/auths",
  "grok2api_auth_dir": "grok2api_auth",
  "email_provider": "cloudflare",
  "proxy": "http://127.0.0.1:8200",
  "enable_nsfw": false,
  "register_workers": 3
}
```

`cpa_auth_dir` 只是注册落盘目录。使用前必须跑 `deploy/import_to_grok2api.py` 导入 Grok2API。不要把这个目录当成 CPA 使用端。

面板环境：

```bash
cat > .env.monitor <<EOF
MONITOR_HOST=127.0.0.1
MONITOR_PORT=8787
MONITOR_TOKEN=<64-hex>
PANEL_INCLUDE_TAIL=0
CPA_AUTH_DIR=/home/YOU/grok-stack/cpa/auths
EOF
chmod 600 .env.monitor
```

## 4. 启动

前台：

```bash
set -a && source .env.monitor && set +a
.venv/bin/python -u webui/monitor.py
```

无 `DISPLAY` 时面板会自己套 `xvfb-run`。systemd 示例：  
https://github.com/lij768423-svg/grok-register-panel/blob/main/deploy/grok-register-panel.service.example

## 5. 代理池

面板「代理池」导入，例如：

```text
http://127.0.0.1:8201
http://127.0.0.1:8202
http://127.0.0.1:8203
```

规则（代码保证，AI 不要改逻辑）：

- 有面板池时，worker **只**用 enabled + healthy 的条目  
- 一个账号从打开注册页到 OAuth **同一条出口**  
- 全员冷却 / 全员挂掉 → 任务停，不要回退到 `config.proxy` 乱打

## 6. 邮箱

在面板「邮箱服务」选 provider，填 Key，点测试。  
Outlook 四段库存可直接给 `outlook_rt`（jsonl 或 `email----pass----client_id----refresh_token`）。

## 7. 风控

- `botFlagSource` 1/2 或 `policy=deny`：隔离，不换 OAuth  
- JWT `bfs` claim：与 botFlag 独立，面板可扫 CPA 目录  

详见面板 README「风控早停 / BFS / SSO 风控」。

## 8. 启动任务

1. 设 workers（建议先 2–3）  
2. 再跑 N = 1 做验收  
3. POST `/api/start` 必须带 `Authorization: Bearer $MONITOR_TOKEN`  
4. 日志：`log/orch100-stdout.log`、`log/batch-orch-*.log`

成功行特征：

- `绑定代理: http://127.0.0.1:…`  
- 注册成功 / SSO  
- `[CPA] SSO → … 换 token`  
- `cpa_auth` 下新增 `xai-*.json`
