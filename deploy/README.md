# deploy/

| 文件 | 作用 |
| --- | --- |
| `one-click.sh` | 克隆注册机 + 装面板 + 下插件 + 起 CPA |
| `docker-compose.yml` | 仅 CPA + 插件卷 |
| `config.yaml.example` | CPA 最小配置（含 grok2api-egress） |
| `.env.example` | 可选覆盖 |

## 用法

```bash
# 默认装到 ~/grok-stack
./deploy/one-click.sh

# 指定目录
GROK_STACK_DIR=/opt/grok-stack ./deploy/one-click.sh

# 只装注册机
SKIP_CPA=1 ./deploy/one-click.sh

# 用户已有 CPA，只装面板
SKIP_CPA=1 ./deploy/one-click.sh
# 然后按 docs/05 把 .so 拷进现有 plugins/
```

脚本幂等：目录已存在则 `git pull --ff-only`，不覆盖已有 `config.json` / `.env.monitor` / `config.yaml`。

## 跑完以后

1. `source ~/grok-stack/grok-register-panel/.env.monitor`  
2. 打开 `http://127.0.0.1:8787`  
3. CPA 管理台 `http://127.0.0.1:8317`（密钥在 `~/grok-stack/cpa/config.yaml` 的 `secret-key`）  
4. 按 [docs/03-what-ai-needs.md](../docs/03-what-ai-needs.md) 填代理和邮箱  
5. [docs/08-verify.md](../docs/08-verify.md)
