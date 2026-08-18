# deploy/

| 文件 | 作用 |
| --- | --- |
| `one-click.sh` | 装注册机，clone Grok2API / Guard 源码 |
| `start-panel.sh` | 启动注册面板 |
| `import_to_grok2api.py` | **把注册 json 转成 grok_build 并导入 Grok2API** |
| `../grok2api-egress-enhancements/scripts/from_residential.py` | 家宽 dump → Mihomo + 节点 + Guard 默认 |

主路径见 [AI_GROK2API_INSTALL](https://github.com/lij768423-svg/grok2api-egress-enhancements/blob/main/docs/AI_GROK2API_INSTALL.md)。CPA compose 不用。

## 转换导入

```bash
export G2A_URL=http://127.0.0.1:8181
export G2A_USER=admin
python3 import_to_grok2api.py \
  --auth-dir ~/grok-stack/grok-register-panel/cpa_auth \
  --also-dir ~/grok-stack/grok-register-panel/grok2api_auth \
  --password-file /path/to/admin-password.txt \
  --assign-nodes 48,50,52
```

详见 [docs/05-grok2api.md](../docs/05-grok2api.md)。
