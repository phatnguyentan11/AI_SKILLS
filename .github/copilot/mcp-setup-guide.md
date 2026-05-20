# MCP Setup Guide

Manual steps to enable the MCP toolbelt declared in `.github/copilot/mcp-server-registry.md` and consumed via `.vscode/mcp.json` / `.mcp.json`.

## Prerequisites (Windows)

```powershell
node --version    # >=18.17
npm --version
git --version     # >=2.40
gh --version      # GitHub CLI for PR ops
```

## Per-server setup

### MCP-002 playwright

```powershell
npx -y @playwright/mcp@latest --help
# First run downloads Chromium (~300 MB) to %USERPROFILE%\AppData\Local\ms-playwright
```

Override `--allowed-origins` per project by editing `.vscode/mcp.json` to add your test domains. Never use `--allow-unrestricted-file-access` (blocked by `BR-MCP-001`).

### MCP-003 filesystem-docs

No setup required. Confirm the three folders exist:

```powershell
Test-Path .\docs, .\specs, .\samples
```

### MCP-004 github

```powershell
# Generate a fine-grained PAT scoped to the target repo (no admin, no delete_repo)
[Environment]::SetEnvironmentVariable("GITHUB_MCP_TOKEN", "<pat>", "User")
```

## Verify all servers

```powershell
powershell -File .github/skills/mcp-integration-governance/scripts/verify-mcp.ps1
```

## Use from clients

| Client               | Auto-loads                                                      |
| -------------------- | --------------------------------------------------------------- |
| VS Code Copilot Chat | `.vscode/mcp.json` (workspace-level)                            |
| Claude Code          | `.mcp.json` (project-level)                                     |
| Cursor               | `.mcp.json` (project-level)                                     |
| Copilot Cloud Agent  | `.github/copilot/cloud-agent-config.yml` referencing both files |

## Troubleshooting

- **OAuth fails on Windows behind proxy**: set `HTTPS_PROXY` + `NO_PROXY=localhost,127.0.0.1`.
- **Chromium download blocked**: use bank-internal mirror via `PLAYWRIGHT_DOWNLOAD_HOST`.
- **`mcp-remote` cannot store token**: install `keytar` via `npm i -g keytar` (uses Windows Credential Manager).
- **Filesystem MCP returns empty**: paths are workspace-relative; open the correct folder as root in VS Code.

## Security reminders

- Never commit `.vscode/mcp.local.json` or `.mcp.local.json` (add to `.gitignore` if you create local overrides).
- Pre-push governance scan (`BR-MCP-003`) blocks plaintext tokens.
- Quarterly review per `mcp-server-registry.md`.
