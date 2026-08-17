# AGENTS.md — 给部署 AI 的硬性说明书

你正在部署 **lij768423-svg/grok-fullchain**。  
这是编排仓库，真正的代码在下游仓库。先读完本文再碰机器。

## 0. 角色

- **用户**得到：注册机 Web 面板 + CPA（可调用 Grok）+ 出口守护插件 UI。  
- **你（AI）**负责：装软件、生成空配置、对齐目录、跑通健康检查。  
- **用户自己**负责：代理、邮箱、密钥、是否对公网暴露。

不要替用户购买、破解或填写来路不明的账号包。用户如果自己提供 Outlook `email----pass----client_id----refresh_token` 库存，按注册机文档导入即可。

## 1. 先问用户（缺一项就停）

完整清单见 [docs/03-what-ai-needs.md](docs/03-what-ai-needs.md)。最少要有：

1. Linux 主机（推荐 Ubuntu 22.04+ x86_64 或 arm64），能装 Docker + Python 3.10+  
2. 用户是否允许安装系统包（`xvfb`、`python3-venv`、浏览器依赖）  
3. 安装根目录，默认 `~/grok-stack`  
4. 面板监听：默认 `127.0.0.1:8787`（不要擅自改成 `0.0.0.0`）  
5. 邮箱方案：Cloudflare 临时邮 / DuckMail / Outlook RT 库存，三选一先跑通  
6. 至少 1 条用户自有 HTTP/SOCKS 代理（或本机 Mihomo mixed 口）  
7. 要不要一起起 CPA + 守护插件（默认 **要**）

没有代理也可以把面板先装起来，但 **不要点启动注册**。

## 2. 禁止

- 不要把 `MONITOR_TOKEN`、代理密码、refresh_token 写进 git 或聊天回显全文  
- 不要改用户已经在跑的生产 Grok2API / `mihomo-grok-kookeey` / `8001-8011`  
- 不要把注册机和现网使用出口配成同一个会互相抢会话的 sticky 用户名  
- 不要在未备份的情况下覆盖 `config.json` / `proxy_pool.json`  
- 不要声称“已注册成功”除非日志里有 SSO 且（若开了 CPA）出现 `xai-*.json`

## 3. 标准落地顺序（不可跳）

```text
A. 读 README + 本文 + docs/03
B. ./deploy/one-click.sh          # 或按 docs/04 + docs/05 手装
C. 把用户的代理导入面板代理池并探活
D. 配置邮箱 provider 并点「测试连接」
E. 启动 CPA，确认插件「已注册 / 生效中」，菜单有「出口守护」
F. 在守护插件里添加与面板相同的出口节点
G. 面板 cpa_auto_add=true，cpa_auth_dir 与 CPA auths 对齐
H. 先跑 1 个账号验收（docs/08）
I. 再把 workers / 再跑 N 调到用户要的规模
```

## 4. 克隆地址（只准用这些）

```text
https://github.com/lij768423-svg/grok-fullchain.git
https://github.com/lij768423-svg/grok-register-panel.git
https://github.com/lij768423-svg/grok2api-egress-enhancements.git
https://github.com/router-for-me/CLIProxyAPI.git
```

插件二进制：

```text
https://github.com/lij768423-svg/grok2api-egress-enhancements/releases/latest
```

Grok2API 本体 **不是** 一键默认项。用户明确说要 Grok2API 再装：

```text
https://github.com/lij768423-svg/grok2api.git
https://github.com/chenyme/grok2api.git
```

## 5. 成功标准（你必须亲自检查）

复制 [docs/08-verify.md](docs/08-verify.md) 打勾。最低：

- `curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8787/` 为 `200`  
- 未带 token 的 `POST /api/start` 为 `401`  
- CPA 容器 healthy；插件目录存在 `grok2api-egress.so`  
- 用 1 条代理 + 1 个邮箱跑通后，`cpa_auth/xai-*.json` 出现且含 `refresh_token`  
- 守护 UI 能看到节点；把该账号的 `proxy_url` 绑到节点后，CPA 能完成一次 chat

## 6. 回滚

一键安装根目录整个删掉即可，不碰用户其它 compose。  
若你改过现网文件：先从用户指定的 `backups/` 恢复，禁止 `docker compose down` 整个无关项目。

## 7. 对用户说话的方式

完成后用一张表汇报：

| 项 | 值 |
| --- | --- |
| 面板 | URL |
| MONITOR_TOKEN 文件 | 路径（不要打印 token 正文） |
| CPA | URL |
| 插件状态 | 已生效 / 失败原因 |
| 还缺用户填的 | 代理 / 邮箱 / … |

然后停下来等用户填材料，不要自己发明 Key。
