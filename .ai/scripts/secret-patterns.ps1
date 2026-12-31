# Token formats shared by the secret-rule hook and the CI secret scan. Dot-source it. Match case-sensitively.
$SECRET_PATTERNS = @(
  @{ Pattern = '-----BEGIN ([A-Z]+ )*PRIVATE KEY-----'; Kind = 'private key' },
  @{ Pattern = '\bgh[pousr]_[A-Za-z0-9_]{30,}'; Kind = 'GitHub token' },
  @{ Pattern = '\bgithub_pat_[A-Za-z0-9_]{40,}'; Kind = 'GitHub fine-grained token' },
  @{ Pattern = '\bglpat-[A-Za-z0-9_-]{20,}'; Kind = 'GitLab token' },
  @{ Pattern = '\b(AKIA|ASIA)[0-9A-Z]{16}\b'; Kind = 'AWS access key' },
  @{ Pattern = '\bxox[abeprs]-[A-Za-z0-9-]{10,}'; Kind = 'Slack token' },
  @{ Pattern = '\bsk-(ant|proj|svcacct|admin)-[A-Za-z0-9_-]{20,}'; Kind = 'Anthropic or OpenAI key' },
  @{ Pattern = '\bsk-[A-Za-z0-9]{40,}'; Kind = 'OpenAI key' },
  @{ Pattern = '\bAIza[A-Za-z0-9_-]{35}'; Kind = 'Google API key' },
  @{ Pattern = '\b[rs]k_live_[A-Za-z0-9]{20,}'; Kind = 'Stripe key' },
  @{ Pattern = '\bnpm_[A-Za-z0-9]{36}'; Kind = 'npm token' }
)
