# CPA + 出口守护细装

代码与插件文档：

- CPA 宿主：https://github.com/router-for-me/CLIProxyAPI  
- 插件仓库：https://github.com/lij768423-svg/grok2api-egress-enhancements  
- 插件 README：https://github.com/lij768423-svg/grok2api-egress-enhancements/blob/main/cpa-plugin/README.md  
- AI 运维长文：https://github.com/lij768423-svg/grok2api-egress-enhancements/blob/main/cpa-plugin/AI_USAGE_GUIDE.md  
- Release：https://github.com/lij768423-svg/grok2api-egress-enhancements/releases/tag/v1.0.9

## 1. 插件是什么

`grok2api-egress` 是 CPA 的 **c-shared .so**，不是 Grok2API sidecar。

它做：

- 节点 CRUD（proxy URL）  
- 把 `xai-*.json` 的 `proxy_url` 粘到节点  
- 被动 Usage TPS + 主动 chat 探针  
- 隔离坏出口并迁号  

它不做：注册、收 OTP、管 Mihomo。

## 2. 一键默认布局

```text
~/grok-stack/cpa/
├── docker-compose.yml      # 本仓库 deploy/docker-compose.yml
├── config.yaml             # 按官方 CPA 生成，加上 plugins
├── plugins/grok2api-egress.so
├── plugin-data/egress-guard/state.json
└── auths/                  # 与注册机 cpa_auth_dir 相同
```

## 3. 安装插件（不要源码乱交叉编译）

```bash
ARCH=$(uname -m)
# x86_64 -> linux_amd64 ; aarch64 -> linux_arm64
VER=1.0.9
curl -fsSL -o /tmp/egress.zip \
  "https://github.com/lij768423-svg/grok2api-egress-enhancements/releases/download/v${VER}/grok2api-egress_${VER}_linux_amd64.zip"
unzip -o /tmp/egress.zip -d /tmp/egress
cp /tmp/egress/grok2api-egress.so ~/grok-stack/cpa/plugins/
```

arm64 把文件名改成 `_linux_arm64.zip`。

商店安装（CPA 配置）：

```yaml
plugins:
  store-sources:
    - "https://raw.githubusercontent.com/lij768423-svg/grok2api-egress-enhancements/main/cpa-plugin/registry.json"
```

搜 `grok2api-egress` / `Grok Egress`。

## 4. 插件 YAML（CPA 插件配置）

```yaml
state_file: /CLIProxyAPI/plugin-data/egress-guard/state.json
rotation_url: ""          # 没有受信任换 IP 服务就留空
rotation_token_env: EGRESS_ROTATION_TOKEN
rotation_timeout_seconds: 45
```

## 5. 启动后你必须看到

1. 插件开关 **开**  
2. 徽章 **已注册 / 生效中**（不要停在「未生效」）  
3. 左侧 **出口守护**  

若一直未生效：换 v1.0.8+（老版本 register 会扫完全部 auth，号多时失败）。`.so` 必须和 CPA **同架构同 libc**（官方镜像 Debian/glibc，Alpine 要自己编）。

## 6. 第一次用守护

1. 添加节点：名称 `res-01`，URL `http://127.0.0.1:8201`，容量按家宽承受力（先 20–50）  
2. 连通测试：应返回住宅出口 IP，不是机房 IP  
3. Rebalance：把现有 xAI 账号均分  
4. 质量测试：应有 output token，TPS 不是几千的假流式  
5. 策略先用默认 hybrid；`min_healthy_nodes` 至少 1

## 7. 和注册机对齐

| 注册机 | CPA |
| --- | --- |
| `cpa_auth_dir` | compose 里 `auths` 卷 |
| 面板代理 `127.0.0.1:8201` | 守护节点同一 URL |
| 新号写入 `xai-*.json` | CPA 热加载同一目录 |

不要把注册 worker 绑在「使用侧已经高负载」的同一 sticky 端口上。给注册单独一组 listener。
