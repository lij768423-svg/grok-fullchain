# AI 必须向用户收集的材料

**默认交付：新目录里的 Grok2API + Quality Guard，家宽有几条就开几个节点。**  
不要先让用户选 A/B/C。不要只收 1 条代理。规范：  
https://github.com/lij768423-svg/grok2api-egress-enhancements/blob/main/docs/AI_GROK2API_INSTALL.md

仓库不提供账号、家宽、邮箱、Grok2API 密码。

---

## 0. 开场只问这两样

把这段原样丢给用户：

```text
主路径是 Grok2API + Quality Guard，不要装 CPA。
你把全部家宽 sticky 一行一条贴过来，我按每条一个节点装到 ~/grok-stack。
只贴一条但其实买了多条：把 sid / 每一行补全再发。

还需要确认：
- Linux + Docker，新目录（不覆盖现网）
- 有邮箱就一起装注册机；没有也行，先把出口和 Guard 拉起来
```

用户贴完家宽就开干。不要问「要不要先单节点验证」。

有现成 Grok2API、用户禁止动 compose 时，才改成「只导入、不改栈」。没说 = 按 fork 新建。

---

## 1. 开场问卷（家宽优先）

机器和邮箱可后补。家宽必须一次贴全。

```text
install_dir = ~/grok-stack
docker_ok = yes
g2a_exists = no          # yes 且用户禁止改栈时，只导入

## 家宽（全部，一行一条）
residential_dump =
  - http://USER:PASS@HOST:PORT
  - HOST:PORT:USER:PASS
  - http://ACCOUNT-region-US-sid-XXXX-t-10:PASS@HOST:PORT

## 邮箱（要注册机才填，可空）
email_provider = cloudflare | duckmail | outlook_rt | yyds | mailnest | moemail | cloudmail

# cloudflare（自建 temp-mail Worker）
cloudflare_api_base = https://
cloudflare_api_key_file =
cloudflare_auth_mode = none | bearer | custom
cloudflare_custom_auth =
default_domains = example.com
cloudflare_randomize_subdomain = true

# duckmail
duckmail_api_key_file =
duckmail_api_base = https://api.duckmail.sbs

# outlook_rt
outlook_rt_inventory = /path/to/outlook.jsonl
# 每行：email----password----client_id----refresh_token
# 或 jsonl：{"email","refresh_token"}

# yyds / mailnest / moemail / cloudmail 见 §3

## Grok2API
g2a_url = http://127.0.0.1:8000
g2a_user = admin
g2a_pass_file = /path/to/admin-password.txt
```

家宽交给 `scripts/from_residential.py`，不要让用户自己填 `reg_proxy_urls` / `assign_nodes`。N≥4 时脚本自动拆注册口和使用口。

用户回完后，你应能填满文末「收齐确认表」。缺必填就只追问缺的那几行。

---

## 2. 机器

| 项 | 默认 | 谁提供 | 卡死条件 |
| --- | --- | --- | --- |
| OS | Ubuntu 22.04+ | 用户 | 非 Linux/macOS：先说 Windows 批处理是实验性 |
| 内存 | ≥ 8 GB（3 worker） | 用户 | < 4 GB 只允许 workers=1 |
| 磁盘 | ≥ 20 GB | 用户 | Camoufox 引擎几百 MB + 镜像 |
| sudo | 装 `xvfb`、系统库、Docker | 用户 | 无 sudo：只能用已有 Python/Docker，缺库就停 |
| 安装目录 | `~/grok-stack` | 用户或默认 | 目录已有生产数据：不要覆盖 `config.json` |
| bind / 端口 | `127.0.0.1:8787` | 用户或默认 | 占用就换 `panel_port`；**禁止**绑 `0.0.0.0` |
| Docker | 默认需要 | 用户 | 无 Docker：只能先装注册机面板 |
| systemd | 可选 | 用户点头 | 不主动装 |

AI 生成、用户不用给：

- `MONITOR_TOKEN`（一键脚本写进 `.env.monitor`，只回报文件路径）
- venv、`camoufox fetch`

系统包（有 sudo 时 AI 装）：

```bash
sudo apt-get install -y python3 python3-venv python3-pip xvfb \
  libgtk-3-0 libasound2t64 || sudo apt-get install -y libasound2
```

---

## 3. 邮箱（要注册机才填，三选一）

面板「邮箱服务」保存后写 `config.json`（0600）。密钥走文件或面板粘贴，**不要回显到聊天**。

### 3.1 Cloudflare 临时邮（自建 Worker）

用户给：

| 字段 | 例子 / 说明 |
| --- | --- |
| `cloudflare_api_base` | `https://mail.example.com`（Worker 根，不要抄别人的域名） |
| 鉴权 | `cloudflare_api_key` 或 `cloudflare_custom_auth` |
| `cloudflare_auth_mode` | `none` / `bearer` / `custom` |
| `defaultDomains` | 能收信的域，如 `box.example.com` |
| `cloudflare_randomize_subdomain` | 泛域收信才开 `true`；否则 `false` |

连通：面板点「测试当前提供商」。AI 可用用户给的 base 打一次 domains/new_address（不要打印 key）。

### 3.2 DuckMail

用户给：`duckmail_api_key`（文件路径）+ 可选 `duckmail_api_base`。  
域名由上游分配，**不要**给用户做自定义域名池。

### 3.3 Outlook RT 库存

用户给一份本地库存，**不要**让用户在聊天里贴 refresh_token 全文：

```text
# 文本
email----password----client_id----refresh_token

# 或 jsonl
{"email":"...","refresh_token":"..."}
```

字段：

| 字段 | 默认 |
| --- | --- |
| `outlook_rt_inventory` | 库存路径 |
| `outlook_rt_used_path` | 默认同路径 `.used` |
| `outlook_rt_client_id` | 可空；默认面板里的公共客户端 |

测试只验证能刷 Graph，不把该行标已用。

### 3.4 其它（有现成实例再选）

| Provider | 用户要给 |
| --- | --- |
| YYDS | `yyds_api_key` 或 `yyds_jwt`，可选 `yyds_default_domain` |
| MailNest | `mailnest_api_key`，可选 `mailnest_project_code`（默认 `x-ai001`） |
| MoeMail | `moemail_api_base`、`moemail_api_key`，可选 domain / `moemail_expiry_ms` |
| CloudMail | `cloudmail_url`、`cloudmail_admin_email`、`cloudmail_password` |

域名轮换（高级、可空）：用户自有根域/子域列表 + 绑定 provider。DuckMail / MailNest 不能伪造域名池。

**邮箱没测通 = 不准点启动。**

---

## 4. 代理 / 出口

### 4.1 家宽整包（默认必填）

用户把**全部** sticky 贴给你，不是「至少 1 条」。格式任选：

```text
http://127.0.0.1:8201
http://USER:PASS@HOST:PORT
HOST:PORT:USER:PASS
socks5://127.0.0.1:1080
```

AI 必须问两句，不要问「1024 还是 Kookeey」当分类：

1. **同一 URL 连 3 次，出口 IP 是否相同？**（sticky / 池 / 不知道）
2. **mihomo（或供应商）配置里 `server:` 主机名是什么？** 以 yaml 为准，不以面板显示名为准。

规则：

- 有面板池时，worker **只**用 enabled + healthy，不回退 `config.proxy`
- 一号从打开注册页到 OAuth **同一条出口**
- 全员冷却 → 任务停，不要换未知代理硬打
- **注册口和使用口不要抢同一 sticky session / 同一 listener**

供应商账密只放 Mihomo。应用层只填 listener。

```bash
python3 ~/grok-stack/grok2api-egress-enhancements/scripts/from_residential.py \
  ~/grok-stack/residential.dump --out-dir ~/grok-stack/egress-gen
```

N 条家宽 → N 个 listener。N≥4 自动拆 8201+ 注册 / 8301+ 使用。  
每个口测 3 次 IP。两个节点出口 IP 相同要标出来。

### 4.2 使用侧节点

| 项 | 谁做 | 说明 |
| --- | --- | --- |
| listener | 脚本 | `8301+` |
| Grok2API 节点 | AI 按 `nodes.json` 建 | `proxyPool=false`，一条 session 一个 |
| rotator | 可选 | 用户没给 webhook 就先不换 IP |

不要把注册口建成 Guard 节点。出口原则见 [06-egress-and-mihomo.md](06-egress-and-mihomo.md)。

---

## 5. Grok2API

### 5.1 已有实例（用户禁止改栈时）

用户给：

| 项 | 默认 | 备注 |
| --- | --- | --- |
| `g2a_url` | 用户现网，常见 `:8181` 或官方 compose `:8000` | 以用户为准 |
| `g2a_user` | `admin` | |
| `g2a_pass_file` | 密码**文件路径** | 不要把密码打到聊天 |
| `assign_nodes` | 可空 | 空 = 导入 + enable，不挂节点 |
| 能否改 compose | **默认否** | 未点头禁止动 |

AI 先：

```bash
curl -s -o /dev/null -w '%{http_code}\n' "$G2A_URL/"
# 再用密码文件走 /api/admin/v1/auth/login，成功即可；token 不打印
```

### 5.2 新建一套（默认）

按 [lij768423-svg/grok2api](https://github.com/lij768423-svg/grok2api) 在 **新目录** 新建。用户没说已有现网，就走这里。

用户给 / 确认：

| 项 | 说明 |
| --- | --- |
| 新目录 | 默认 `~/grok-stack/grok2api`，不得覆盖已有生产 compose |
| 对外端口 | 默认文档写 `8181`；上游 compose 常见 `8000`，以用户选定为准 |
| admin 密码 | 用户自定，写入 `admin-password.txt`（0600） |
| `jwtSecret` / `credentialEncryptionKey` | AI 用 `openssl` 生成，写入 `config.yaml`，不回显 |
| 使用侧节点 URL | 本机 listener，如 `http://127.0.0.1:8301` |

AI 做：clone、写 `config.yaml`（含 `qualityGuard`）、在**新目录**执行  
`docker compose --profile quality-guard up -d --build`。  
**禁止**对用户现网目录 compose up。

`config.yaml` 最少：

```yaml
secrets:
  jwtSecret: "<openssl rand -hex 32>"
  credentialEncryptionKey: "<openssl rand -base64 32>"
bootstrapAdmin:
  username: "admin"
  password: "<from admin-password.txt>"
```

### 5.3 导入还要什么

转换脚本自己读注册目录。用户不用再给 json 内容。

```bash
export G2A_URL=...
export G2A_USER=admin
export G2A_PASS_FILE=...
python3 deploy/import_to_grok2api.py \
  --auth-dir ~/grok-stack/grok-register-panel/cpa_auth \
  --also-dir ~/grok-stack/grok-register-panel/grok2api_auth \
  --assign-nodes NODE1,NODE2
```

`bfs=true` 跳过。已存在 email 跳过。细节见 [05-grok2api.md](05-grok2api.md)。

---

## 6. Quality Guard（默认开，不要再问「开不开」）

Guard 是 Grok2API sidecar，UI 在 `{g2a_url}/quality-guard`。  
字段见 [sidecar/QUALITY_GUARD.md](https://github.com/lij768423-svg/grok2api-egress-enhancements/blob/main/sidecar/QUALITY_GUARD.md)。  
默认值以 `egress-gen/guard.json` 为准（使用侧 ≥3 = lab：`passive` / `softTPS=200` / `failClosed=true`）。

### 6.1 不要再让用户拍板的开关

| 项 | 默认 | 只有用户反对才改 |
| --- | --- | --- |
| 开不开 Guard | **开**，`passive` | 用户明确说先关 |
| 守护哪些 node | 使用侧全部，ID 留空自动发现 | |
| 换 IP | 没 webhook 就不 rotate | |
| `failClosed` | 使用侧 ≥3 为 true | |
| `min_healthy_nodes` | 3 节点→2；≥4 节点→3 | |
| Rank | `ENABLED=true`，`DRY_RUN=true` | 跑过一天再问能不能实迁 |

用户**不用**自己编 TPS。AI 用保守默认，告诉用户可在 UI 热改：

```yaml
qualityGuard:
  enabled: true
  model: "grok-4.5"
  mode: passive
  activeInterval: 30m
  passivePollInterval: 5s
  softTPS: 500
  hardTPS: 1000
  consecutiveSoft: 2
  consecutiveErrors: 2
  quarantineDuration: 30s
  noAccountBackoff: 5m
  minimumHealthyNodes: 3
  maxOutputTokens: 384
  failClosed: false
  minimumGenerationWindow: 1s
  rotationURL: "<user or empty>"
  rotationToken: "<file, never chat>"
  nodeIDs: [<use-side ids>]
  rotatableNodeIDs: [<sticky ids only>]
```

说明给用户听：

- UI 热改只影响 `mode` / 间隔 / TPS / consecutive / quarantine / min_healthy
- `failClosed`、节点名单、rotation 要改 yaml → 主服务重写 bootstrap → 重启 sidecar
- 改了 yaml 的 `softTPS` 若 UI 里已有 runtime-config，**不会**立刻覆盖
- 官方 compose 要用 profile：`docker compose --profile quality-guard up -d`
- 一键脚本只 clone；Guard 由你在新栈 `compose --profile quality-guard` 拉起

### 6.2 开 Guard 前必须已经有的

1. Grok2API 能登录  
2. 使用侧节点已经按家宽条数建好（URL 指向 listener）  
3. 主动探针可以等有号再打；被动模式可以先开  
4. 注册口没指到这些节点  

缺节点：回去把家宽拆完，不要关 Guard 交差。

---

## 7. 密钥分工（禁止打到聊天）

| 项 | 谁生成 | 落盘 | 聊天里只说 |
| --- | --- | --- | --- |
| `MONITOR_TOKEN` | 一键脚本 | `grok-register-panel/.env.monitor` | 路径 |
| 邮箱 API key / JWT | 用户 | `config.json` 0600 | 「已写入，测试通过/失败」 |
| 代理账密 | 用户 | Mihomo 或 `log/proxy_pool.json` | listener 端口 |
| Grok2API admin 密码 | 用户 | `admin-password.txt` | 路径 |
| jwt / 加密密钥 | AI `openssl` | `config.yaml` | 「已生成」 |
| Guard `internal_token` | grok2api 写 bootstrap | volume | 不要 cat |
| rotation token | 用户 | env / 文件 | 路径 |

`PANEL_INCLUDE_TAIL` 保持 `0`。

---

## 8. 范围开关（每次开干前再确认）

1. 现网 Grok2API：**禁止**改 compose；新目录可以 `compose up`  
2. 要不要 systemd 自启面板（默认否）  
3. 第一次注册 N=**1**、workers=**1**；用户没说批量不准加并发  
4. Guard 默认开；Rank 默认 dry-run

---

## 9. 收齐就能跑 / 缺了就停

| 目标 | 必填齐了就可以 | 缺任何一项就停 |
| --- | --- | --- |
| 起面板 | 机器 + `install_dir` + sudo 或已有依赖 | OS 不支持且无 Python 3.10 |
| 注册 1 号 | 面板起来 + 邮箱测试通过 + ≥1 条探活成功的代理 | 邮箱 401、代理全灭 |
| 导入 | `xai-*.json` ≥1 + `g2a_url` + 密码文件能 login | 登录失败、目录无 json |
| 挂节点 | 上一项 + `assign_nodes` 在管理端真实存在 | id 是猜的 |
| 开 Guard | 使用侧节点 + 节点上有号 + 用户选了 mode | 还在用注册口当使用口 |

---

## 10. 用户粘贴块（让他整段回）

```text
install_dir=~/grok-stack
docker_ok=yes
g2a_exists=no

# 家宽全部贴在下面，一行一条
residential_dump=
http://USER:PASS@HOST:PORT
HOST:PORT:USER:PASS

email_provider=
# cloudflare_api_key_file=
# outlook_rt_inventory=
```

---

## 11. 你问完后自己填的确认表（汇报用，可给用户看）

| 项 | 值 |
| --- | --- |
| 家宽 | 贴了 N → 使用 x + 注册 y |
| 出口 IP | 端口 → IP；重复标出 |
| Grok2API | URL；login 是否成功（不写密码） |
| Guard | failClosed / softTPS / 是否在跑 |
| 像不像 lab | 使用侧≥3 且 Guard 已开 = 接近 |
| 面板 / 邮箱 | 有才填 |
| 还缺 | 一项一行 |

---

## 12. AI 对用户怎么说（短版，可直接发）

「把全部家宽 sticky 一行一条贴过来（URL / `host:port:user:pass` / 带 sid 的都行）。我按每条一个节点装 Grok2API + Quality Guard。不要只发一条。有邮箱再一起装注册机；没有也行。」
