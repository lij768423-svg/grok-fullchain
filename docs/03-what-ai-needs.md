# AI 必须向用户收集的材料

缺项就问，不要猜。问的时候用下面这张表。

## A. 机器

| 项 | 默认 / 建议 | 为什么 |
| --- | --- | --- |
| OS | Ubuntu 22.04+，x86_64 或 arm64 | Camoufox + CPA 插件 `.so` 按架构分发 |
| 内存 | ≥ 8 GB（3 worker 起步） | 每个 Camoufox 很吃内存 |
| 磁盘 | ≥ 20 GB | 浏览器、venv、CPA 镜像 |
| 是否 root / sudo | 装 `xvfb`、Docker 需要 | 没有 sudo 就只能用已有环境 |
| 安装目录 | `~/grok-stack` | 一键默认 |
| 能否动 Docker | 是 | CPA 一键用 compose |

## B. 网络与出口

| 项 | 用户要提供 | 占位符 |
| --- | --- | --- |
| 至少 1 条住宅/ISP HTTP 或 SOCKS | URL | `PROXY_URL` |
| 可选：Mihomo 已在本机 | mixed 口列表 | `http://127.0.0.1:8201` … |
| 注册与使用是否拆开 session | 建议拆 | 见 docs/06 |

AI 不要问「1024 还是 Kookeey」当唯一分类。问：**这条 URL 是否 sticky？server 主机名是什么？**

## C. 邮箱

三选一即可先跑：

| Provider | 用户要给 | 文档 |
| --- | --- | --- |
| Cloudflare 临时邮 | Worker API base、鉴权、域名 | 面板「邮箱服务」 |
| DuckMail | API key | 同上 |
| Outlook RT 库存 | `email----password----client_id----refresh_token` 文本或 jsonl | `email_provider=outlook_rt` |

其它：YYDS、MailNest、MoeMail、CloudMail 见  
https://github.com/lij768423-svg/grok-register-panel/blob/main/README.md

## D. 密钥（由脚本生成或用户指定）

| 项 | 谁生成 | 文件 |
| --- | --- | --- |
| `MONITOR_TOKEN` | 一键脚本随机 | `.env.monitor` |
| CPA 管理密钥 | 用户或脚本 | CPA 配置 |
| 邮箱 API key | 用户 | `config.json`（0600） |

## E. 范围开关

问清楚：

1. 只装注册机？还是注册机 + CPA 守护（默认两者都装）  
2. 要不要 systemd 开机自启  
3. 已有 CPA 的话：**不要新建**，只往现有 `plugins/` 丢 `.so`  
4. 已有 Grok2API 的话：一键不要去改它的 compose

## F. 你问完后应得到的答复模板

```text
install_dir=~/grok-stack
bind=127.0.0.1
panel_port=8787
want_cpa=yes
existing_cpa=no
email_provider=cloudflare | duckmail | outlook_rt
proxy_urls=1+ 条
sudo=yes
```
