# Plan: stand out to cloud security consulting recruiters (with AI)

Ranked by impact ÷ effort. 💲 = recurring cost. Last checked 2026-12-12.

| # | Idea | Impact | Effort | Cost | Why it lands with recruiters |
|---|---|---|---|---|---|
| 1 | GitHub profile + public build log | High | Low (1-2 h) | $0 | Proof of work they can click in 30 seconds |
| 2 | Resume site on Cloudflare Pages, deployed from GitHub | High | Low-Med (2-4 h) | $0 on `*.pages.dev`; domain 💲 yearly | Shows Git-based deploy, DNS, HTTPS. Doubles as P4 |
| 3 | Cloud security assessment write-up: fresh AWS account, Prowler CIS scan, fix findings, re-scan, AI-drafted exec summary | Very high | Med (3-5 h) | $0 on AWS free plan | This *is* the consulting deliverable: findings, risk, remediation, before/after |
| 4 | Secure landing zone as code (Terraform/OpenTofu), scanned in GitHub Actions | High | Med-High | $0 within free tier | IaC + shift-left security is core cloud-consulting work |
| 5 | AI alert-triage agent: Wazuh alert → plain-English summary + suggested rule, human approves | Very high | High (needs P7) | Claude API 💲 per token | Differentiator: practical, safe AI in security ops |
| 6 | Detection engineering: Atomic Red Team / Caldera tests mapped to ATT&CK, caught in Wazuh | High | High (needs P1, P2, P7, P8) | $0 | Shows red + blue thinking |
| 7 | RMM-abuse lab based on CISA AA23-025A | High (MSP angle) | High | $0 | Turns MSP background into a unique story |
| 8 | Certs: AWS Certified Security – Specialty (SCS-C03, now includes GenAI/ML security); Microsoft SC-500 (Cloud and AI Security Engineer) | High | High (weeks) | Exam fee per attempt (price not verified) | HR filters. Note AZ-500 retired Aug 31 2026 |
| 9 | Post each write-up to the site + LinkedIn | Medium | Low | $0 | Keeps you visible; recruiters search LinkedIn |

## This weekend (Dec 12-13)
1. **GitHub live** (#1): sign up/sign in, push build log + profile README. ~1 h.
2. **Resume site v1** (#2): static site from a GitHub repo to Cloudflare Pages on a free `*.pages.dev` URL. Buy the domain later after the P0 decision. ~2-3 h.
3. **AWS security assessment** (#3): create AWS account on the free plan, enable MFA + budget alert, run Prowler, have Claude draft the exec summary, publish the redacted report in the repo. ~3-4 h.

## Cost flags
- AWS free plan: up to $200 credits; plan ends after 6 months or when credits run out; no charges unless you upgrade.
- Azure free: $200 credit for 30 days, 12 months of select free services; services disabled unless you move to pay-as-you-go.
- Cloudflare Pages free plan: $0. Domain via Cloudflare Registrar at cost, yearly 💲.
- Claude API: pay per token 💲. Prototype inside existing Claude plan first.

## Sources
- AWS Free Tier update (Jul 15 2025): https://aws.amazon.com/blogs/aws/aws-free-tier-update-new-customers-can-get-started-and-explore-aws-with-up-to-200-in-credits
- Azure free account: https://azure.microsoft.com/en-us/free/
- Cloudflare Pages limits: https://developers.cloudflare.com/pages/platform/limits · Registrar: https://www.cloudflare.com/products/registrar/
- Prowler (Apache 2.0; AWS, Azure, GCP, M365, IaC; CIS/NIST/SOC2 etc.): https://pypi.org/project/prowler-cloud/
- GitHub profile README rules: https://docs.github.com/en/account-and-profile/how-tos/profile-customization/managing-your-profile-readme
- AWS SCS-C03 announcement: https://aws.amazon.com/blogs/training-and-certification/big-news-aws-expands-ai-certification-portfolio-and-updates-security-certification
- Microsoft SC-500: https://learn.microsoft.com/en-us/credentials/certifications/cloud-and-ai-security-engineer-associate/ · AZ-500 retirement: https://learn.microsoft.com/en-us/credentials/certifications/azure-security-engineer/
- Wazuh quickstart: https://documentation.wazuh.com/current/quickstart.html
- CISA AA23-025A: https://www.cisa.gov/ncas/alerts/aa23-025a
