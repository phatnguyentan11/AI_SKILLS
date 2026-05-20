---
name: mcp-bootstrap
description: Bootstrap a developer workstation with the approved MCP toolbelt (playwright, filesystem-docs, github). Verifies prerequisites, env vars, and connectivity.
---

# /mcp-bootstrap

Use this prompt the first time you open the repository in VS Code / Claude Code / Cursor.

## Steps

1. Read `.github/copilot/mcp-setup-guide.md` and `.github/copilot/mcp-server-registry.md`.
2. Confirm prerequisites:
   - Node >=18.17 (`node --version`)
   - npm and npx available
   - `gh` CLI authenticated (`gh auth status`)
3. Confirm env vars are set for the current user:
   - `GITHUB_MCP_TOKEN`
4. Run `powershell -File .github/skills/mcp-integration-governance/scripts/verify-mcp.ps1` and report each server result.
5. If any server fails, surface remediation from the setup guide — do NOT edit `.vscode/mcp.json` / `.mcp.json` without explicit approval (the registry is the source of truth).

## Hard rules

- Never embed plaintext tokens in MCP config files (`BR-MCP-003`).
- Never add `--allow-unrestricted-file-access` (`BR-MCP-001`).
- Never register a server not in `.github/copilot/mcp-server-registry.md`.

## Output

- Per-server status: OK / failed (with reason).
- Missing env vars list.
- Next action checklist.
