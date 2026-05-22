# API Keys and Local Secrets

Use environment variables for all provider keys. Never paste real keys into prompts, committed configs, markdown docs, MCP examples, command files, or agent prompts.

## Precedence

Use this order when resolving configuration:

1. Existing process environment variables.
2. Local ignored `.claude/.env`.
3. Local ignored hook-specific `.claude/hooks/.env`.
4. CI or deployment secret stores for automated environments.

The committed file is `.claude/.env.example` only. Copy it to `.claude/.env` locally and fill values there.

## Supported Keys

| Variable                | Used by                                | Notes                                                                     |
| ----------------------- | -------------------------------------- | ------------------------------------------------------------------------- |
| `GEMINI_API_KEY`        | Gemini CLI and Gemini-backed skills    | Primary Gemini key name.                                                  |
| `GOOGLE_GEMINI_API_KEY` | Some MCP/tools wrapping Gemini         | Keep in sync with `GEMINI_API_KEY` if the tool expects it.                |
| `OPENAI_API_KEY`        | OpenAI API and Codex API-key workflows | Codex CLI can also use `codex login`; API-key workflows use this env var. |
| `CONTEXT7_API_KEY`      | Context7 MCP examples                  | Use only when the MCP server requires a key.                              |
| `DISCORD_WEBHOOK_URL`   | Notification hooks                     | Treat webhook URLs as secrets.                                            |
| `TELEGRAM_BOT_TOKEN`    | Notification hooks                     | Treat bot tokens as secrets.                                              |
| `TELEGRAM_CHAT_ID`      | Notification hooks                     | Not always secret, but keep local by default.                             |

## Codex Notes

- Prefer `codex login` for interactive local use.
- Use `OPENAI_API_KEY` for CI, scripted, or API-key based Codex/OpenAI workflows.
- Use `codex exec` for non-interactive runs that should finish without a TUI.
- Optional safe project config lives at `.codex/config.example.toml`; copy it to `.codex/config.toml` only if you want Codex project overrides.
- Do not put auth/provider keys in project `.codex/config.toml`; Codex provider/auth settings belong in user-level config or environment.
- For read-only scouting, prefer `codex exec --sandbox read-only --ask-for-approval never`.
- For edit-capable automation, prefer `codex exec --sandbox workspace-write --ask-for-approval on-request`.
- Do not use `--dangerously-bypass-approvals-and-sandbox` unless inside an isolated disposable runner.

## Safety Rules

- Do not commit `.env`, `.mcp.json`, `auth.json`, token files, service account JSON, or generated credential caches.
- Do not put provider keys directly in `.claude/settings.json`, `.claude/.mcp.json.example`, agent prompts, or slash commands.
- When examples need a key, use placeholders such as `your-openai-api-key-here`.
- Before commit, run a staged diff secret scan or use `git-manager`, which blocks common secret patterns.
