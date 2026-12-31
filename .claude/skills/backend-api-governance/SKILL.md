---
name: backend-api-governance
description: Use for backend services, APIs, auth flows, validation, service integration, errors, observability, performance, and data contracts.
version: 1.0.0
last_reviewed: 2026-05-21
---

<!-- Generated from .github/skills/backend-api-governance/SKILL.md by .github/scripts/sync-claude.ps1. Do not edit: change the source and run the script. -->

# Backend API Governance

## When To Use

Use when changing backend code, API routes, service boundaries, authentication, authorization, external integrations, or server-side data handling.

## Rules

- Validate and normalize all inputs at trust boundaries.
- Enforce auth/authz close to protected resources.
- Use explicit error handling without leaking sensitive details.
- Avoid logging credentials, tokens, PII, internal bank identifiers, or full sensitive payloads.
- Preserve backward compatibility unless explicitly approved.
- Add tests for success, failure, authorization, and edge cases.
- Document API, config, and operational changes.
