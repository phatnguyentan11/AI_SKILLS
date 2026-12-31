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

- [ ] Repository owner
- [ ] Security (if risk class >= medium)
- [ ] DBA (if migration)
- [ ] DPO/Compliance (if PII)

---

### Agent metadata (fill if AI-generated)

| Field               | Value                                                                                                             |
| ------------------- | ----------------------------------------------------------------------------------------------------------------- |
| Orchestrator        | planner → /implement                                                                                              |
| Skills used         | banking-grade-engineering, system-analysis, planning-governance, secure-code-review, dotnet-testing, teams-notify |
| Models              | inherit                                                                                                           |
| MCP servers used    | none by default                                                                                                  |
| Teams ping          | posted / skipped / warning                                                                                        |
| Total turns         |                                                                                                                   |
| Token cost (approx) |                                                                                                                   |
| Run id              |                                                                                                                   |
