# Grok2API：转换、导入、守护

这是 **使用端**。注册机不直接给用户调模型。

- Fork：https://github.com/lij768423-svg/grok2api  
- 上游：https://github.com/chenyme/grok2api  
- Guard 补丁：https://github.com/lij768423-svg/grok2api-egress-enhancements  
- 转换脚本：[`deploy/import_to_grok2api.py`](../deploy/import_to_grok2api.py)

## 1. 为什么要转换

面板历史原因把 OAuth 结果写成 `cpa_auth/xai-*.json`。  
Grok2API 要的是 **`provider=grok_build` 的账号对象**，走：

`POST /api/admin/v1/accounts/import`

AI **必须**跑转换脚本，不要让用户去装 CPA 当使用端。

## 2. 输入两种文件

### A. `cpa_auth/xai-email.json`（常见）

扁平字段：`email`、`access_token`、`refresh_token`、`id_token`、`bfs`。

`bfs: true` 的整份丢掉。

### B. `grok2api_auth/g2a-email.json`

可能是嵌套：

```json
{
  "https://auth.x.ai::CLIENT_ID": {
    "email": "a@b.com",
    "key": "<access jwt>",
    "refresh_token": "...",
    "oidc_client_id": "CLIENT_ID"
  }
}
```

脚本会把 `key` 当成 `access_token`。

## 3. 输出

见 AGENTS.md 里的 `grok_build` JSON。`client_id` 缺省用 xAI 公共客户端 `b1a00492-073a-47ea-816f-4c329264a828`。

## 4. 命令

```bash
export G2A_URL=http://127.0.0.1:8181
export G2A_USER=admin
export G2A_PASS_FILE=/path/to/admin-password.txt

python3 deploy/import_to_grok2api.py \
  --auth-dir ~/grok-stack/grok-register-panel/cpa_auth \
  --also-dir ~/grok-stack/grok-register-panel/grok2api_auth \
  --assign-nodes 48,50,52
```

`--dry-run` 只数候选、不登录。  
`--assign-nodes` 留空则只导入 + enable，不挂节点。

脚本会：

1. 登录 admin  
2. 列出已有 `grok_build` email，跳过重复  
3. 每 20 个 multipart import  
4. 全员 `enabled=true`  
5. 按节点列表 round-robin assign  

**不要把 token 打到 stdout。** 只打数量和 HTTP 摘要。

## 5. 把 Grok2API 本身跑起来

一键脚本只 **clone** [lij768423-svg/grok2api](https://github.com/lij768423-svg/grok2api) 和补丁仓库，**不会**替你 `docker compose up` 现网栈。

若用户还没有实例：

1. 按其仓库 README / compose 部署  
2. 打开 `qualityGuard.enabled`  
3. 按 [egress-enhancements](https://github.com/lij768423-svg/grok2api-egress-enhancements) 叠补丁（v3.1.2 起官方已有基础 Guard，增量补丁见该仓库）  
4. 管理端加 egress 节点（URL 用本机 `http://127.0.0.1:使用侧端口`）  
5. 再跑转换脚本  

若用户 **已有** 生产 Grok2API：只跑转换脚本，禁止改他的 compose。

## 6. Quality Guard

UI：Grok2API 前端 `/quality-guard`。  
它是 sidecar，不是 CPA 插件。

开之前先问用户：mode（建议先 `passive`）、守护哪些 node、要不要 rotate。  
进料字段见 [03-what-ai-needs.md](03-what-ai-needs.md) §6。一键脚本不会启动 Guard。

部署说明：补丁仓库 README + `docs/RECOMMENDED_DEPLOYMENT.md`。

注册出口和使用出口拆开 listener。Guard 盯的是 **使用侧节点**。

## 7. 验收

- 管理端能搜到刚导入的 email，`enabled=true`  
- `egressNodeId` 在你指定的节点上  
- 用该账号走 Grok2API 完成一次 Build/chat  
- Guard 页面该节点有流量或探针记录  

CPA 商店、`.so` 插件、8317 端口 **不是**本路径的验收项。
