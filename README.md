# DevSecOps: Container Image Scanning with Trivy in CI/CD

A GitHub Actions pipeline that builds a Docker image, scans it with **Trivy**, uploads findings to the GitHub **Security tab**, and **blocks the pipeline** if HIGH or CRITICAL vulnerabilities are found.

**Status:** Built, not yet verified. Update this line to "Verified" only after the evidence in `docs/evidence/` is real.

## Problem
Container images often ship with outdated base images and vulnerable dependencies. Finding these in production is costly. This project catches them at build time (shift-left security).

## Architecture

```
Developer push / PR
        |
        v
 GitHub Actions
   |-- 1. Unit tests (pytest)
   |-- 2. Trivy fs scan (Dockerfile misconfig + secrets)
   |-- 3. Docker build
   |-- 4. Trivy image scan -> SARIF -> GitHub Security tab
   |-- 5. Trivy gate: FAIL on HIGH/CRITICAL
   '-- 6. (Optional) Push to Amazon ECR via OIDC, only if gate passed
```

## Repository layout

| Path | Purpose |
|---|---|
| `app/` | Minimal Flask app + unit test |
| `Dockerfile` | Hardened image (slim base, pinned deps, non-root, healthcheck) |
| `Dockerfile.vulnerable` | Deliberately outdated image to demonstrate a failing scan |
| `.github/workflows/trivy-scan.yml` | The pipeline |
| `.trivyignore` | Documented risk acceptances (empty by default) |
| `Makefile` | Local build and scan shortcuts |
| `docs/evidence/` | Screenshots proving real runs |

## How to run

**In GitHub:** Actions tab > "Build, Test and Trivy Security Scan" > Run workflow > choose `Dockerfile.vulnerable` (expect FAIL) then `Dockerfile` (expect PASS).

**Locally (CloudShell / Amazon Linux 2023 with Docker + Trivy installed):**
```bash
make scan-vuln   # expected: exit code 1, findings table
make scan        # expected: exit code 0 or only unfixed findings
```

## Design decisions
- **Report and gate are separate steps**, so SARIF is always uploaded even when the gate fails.
- `ignore-unfixed: true` on the gate avoids blocking on CVEs that have no patch yet. Review these periodically.
- Suppressions go in `.trivyignore` with reason, owner and expiry.
- Action versions are pinned. Check for newer releases and update deliberately.
- ECR push uses GitHub OIDC (no long-lived AWS keys).

## Limitations
- Results depend on the Trivy vulnerability database on the day of the run, so exact CVE counts will differ.
- SARIF upload to the Security tab needs a public repo or GitHub Advanced Security on private repos.
- Image scanning does not replace runtime security or dependency review.

## Cost and cleanup
GitHub Actions and Trivy are free for public repos. If you enable ECR, delete the repository and images after testing.

## Author
Muhammad Sheraz Gondal, Gondal Digital Agency
