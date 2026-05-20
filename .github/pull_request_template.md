<!-- Required template for all PRs. Banking-grade. AI-generated PRs MUST fill every section. -->

## Summary

<!-- 1-3 lines. What changed and why. -->

## Scope

- Affected files:
- Affected systems:
- Risk class: low | medium | high | regulated

## Requirement source

<!-- Chat-driven local-loop. Pick one: -->

- [ ] Pasted into Copilot Chat (summarize the requirement in 1-3 lines above)
- [ ] Local file: `<path/to/requirement.md>`
- [ ] Other (describe)

## Verification

- [ ] `dotnet test` (or stack-equivalent) — paste result
- [ ] `dotnet format --verify-no-changes`
- [ ] `powershell -File .github/scripts/pre-push-governance-check.ps1`
- [ ] `powershell -File .github/scripts/lint-skills.ps1`
- [ ] E2E evidence attached (manual, via `/pr-evidence` or `e2e-evidence-attach` workflow_dispatch — not auto-attached)

## Security / privacy / data impact

- PII touched? No / Yes (describe + mitigation)
- Secrets touched? No / Yes (describe + rotation plan)
- Auth/authz changed? No / Yes (describe)
- Migration / DDL? No / Yes (rollback plan below)

## Rollback notes

<!-- Steps to revert. For DB changes, paste the inverse migration. -->

## Docs updated

- [ ] `.github/docs/project-changelog.md`
- [ ] `.github/docs/feature-delivery-log.md`
- [ ] Other:

## Approvals required

- [ ] CODEOWNERS
- [ ] Security (if risk class >= medium)
- [ ] DBA (if migration)
- [ ] DPO/Compliance (if PII)

---

### Agent metadata (fill if AI-generated)

| Field               | Value                                                                                                             |
| ------------------- | ----------------------------------------------------------------------------------------------------------------- |
| Orchestrator        | chat-to-pr (single prompt) — or cloud-orchestrator if cloud-agent mode                                            |
| Skills used         | banking-grade-engineering, system-analysis, planning-governance, secure-code-review, dotnet-testing, teams-notify |
| Models              | inherit                                                                                                           |
| MCP servers used    | filesystem-docs, github, playwright (optional)                                                                    |
| Hooks fired         | validate-command, secret-scan-hook, post-tool-use-lint                                                            |
| Teams ping          | posted / skipped / warning                                                                                        |
| Total turns         |                                                                                                                   |
| Token cost (approx) |                                                                                                                   |
| Run id              |                                                                                                                   |
