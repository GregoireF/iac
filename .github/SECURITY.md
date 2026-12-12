# Security Policy

## Reporting a vulnerability

**Do not open a public issue for security vulnerabilities.**

Use GitHub's private security advisory feature instead:
**Security → Report a vulnerability** (top of this page).

Alternatively, email: <gfavreau.wrprojects@gmail.com>

### What to include

- Description of the issue and its potential impact
- Steps to reproduce or a proof-of-concept (if safe to share)
- Affected file(s) and line numbers if applicable

### Response timeline

| Step | Target |
|---|---|
| Acknowledgement | 48 hours |
| Severity assessment | 7 days |
| Fix / remediation | Depends on severity — critical issues are prioritised |

---

## Security features in this repository

| Control | Implementation |
|---|---|
| Authentication | GitHub App `gregoiref-iac`, one-hour tokens minted per job — no personal access token reaches OpenTofu |
| Secrets storage | SOPS files encrypted to two age keys (owner, CI); OpenTofu state and plans encrypted on the `tfstate` branch |
| Secret detection | `detect-private-key` pre-commit hook + Trivy |
| IaC scanning | Trivy + Checkov on every PR (SARIF → GitHub Security tab) |
| Dependency updates | Renovate weekly — patch/minor/digest auto-merged after green CI, majors reviewed |
| Branch protection | Ruleset on `main`: pull request, status checks, signed commits, linear history, no deletion, no force-push, no bypass; tags cannot move |
| Commit integrity | SSH-signed, signed-off commits from a single human author (hook + `commit-policy.yml`) |
| Workflow audit | zizmor + actionlint: SHA-pinned actions, no template injection, no persisted credentials |
| OSSF Scorecard | Weekly scoring — results in GitHub Security tab |
| Least privilege | Read-only workflow permissions by default; each job asks for what it writes |
| Reviewed infrastructure | Changes to `terraform/` and `modules/` go through a pull request with the plan posted for review |

Full model: [docs/explanation/security-model.md](../docs/explanation/security-model.md).
