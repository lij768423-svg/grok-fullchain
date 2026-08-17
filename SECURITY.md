# Security

This repository documents a **self-hosted** Grok registration panel and CPA egress-guard plugin.

## Do not commit

- proxy usernames, passwords, session IDs
- mailbox API keys, Outlook refresh tokens
- `MONITOR_TOKEN`, CPA management keys, admin passwords
- live `config.json`, `proxy_pool.json`, `xai-*.json`, `accounts/*.txt`

Use placeholders: `PROXY_URL`, `EMAIL_API_KEY`, `MONITOR_TOKEN`, `CPA_MANAGEMENT_KEY`.

## Runtime defaults we expect

- panel bind `127.0.0.1` or a private Tailscale IP, never `0.0.0.0` without a reverse proxy + token
- `MONITOR_TOKEN` required for start/stop/control
- account, proxy, and auth files `0600`
- Guard rotation webhook only on localhost / docker network, never public internet

## Report

Open a GitHub issue on the affected component repo. Do not paste secrets.
