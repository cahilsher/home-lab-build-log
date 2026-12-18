# Runbook: AWS security assessment with Prowler (weekend project #3)

**Outcome:** a public, redacted consulting-style report: baseline CIS/security findings → fixes → re-scan → executive summary.
**Cost:** $0 on the AWS free plan (no charges unless you upgrade). Do not upgrade the plan for this project.
**Time:** 3-4 h.

## 1. Account setup and guardrails (45 min)
- [ ] Create AWS account → choose the **Free** plan. ([AWS free tier update](https://aws.amazon.com/blogs/aws/aws-free-tier-update-new-customers-can-get-started-and-explore-aws-with-up-to-200-in-credits))
- [ ] Root user: strong password in password manager + MFA. Do not create root access keys.
- [ ] Create an AWS Budgets alert at $1 (also one of the five $20 credit activities).
- [ ] Create an IAM Identity Center or IAM admin user with MFA; use it from here on.
- [ ] **Screenshot nothing yet.** First scan should be the untouched baseline.

## 2. Baseline scan (30 min)
Easiest path: AWS CloudShell (no local install, runs as your signed-in identity).
```bash
cd /tmp
pip install prowler          # Python 3.10-3.13 required
prowler -v
prowler aws --list-compliance   # pick the current CIS AWS framework name from this list
prowler aws                      # full default scan
prowler aws --compliance <cis_framework_from_list>
```
- Permissions Prowler needs: AWS managed `SecurityAudit` + `ViewOnlyAccess` (+ optional `prowler-additions-policy`). An admin user already covers these. ([Prowler AWS auth](https://docs.prowler.com/user-guide/providers/aws/authentication.md))
- Download the output folder (CSV/HTML/JSON) from CloudShell → Actions → Download file. Check `prowler aws --help` for output-format flags.

## 3. Remediate (1-1.5 h): pick 8-12 high-value findings
Typical candidates on a fresh account (confirm against your actual results):
- Root MFA, no root keys, IAM password policy
- CloudTrail multi-region trail with log file validation
- S3 account-level Block Public Access
- EBS default encryption
- GuardDuty / Security Hub / IAM Access Analyzer enabled (check each service's free-trial window and cost before leaving on)
- AWS Config (💲 per recorded item; turn off after the re-scan if not needed)
Record each fix: finding ID, risk, what you changed, console or CLI, evidence screenshot.

## 4. Re-scan + diff (30 min)
- Run the same Prowler commands. Compare PASS/FAIL counts by severity.

## 5. AI-assisted report (45 min)
Feed Claude the **redacted** CSV (strip account IDs, ARNs, emails) and ask for:
1. Executive summary for a non-technical owner (risk in business terms)
2. Top findings table: severity, risk, fix, effort
3. Before/after metrics
4. 30/60/90-day roadmap
Then edit it yourself. Note in the report what AI drafted vs. what you verified.

## 6. Publish
- `assessments/aws-baseline-YYYY-MM/` in the build-log repo: `report.md`, redacted charts/screenshots, sanitized findings CSV.
- Run the redaction checklist first. AWS account IDs, ARNs, and access key IDs must not appear.

## Resume bullet (template)
- Performed a CIS-aligned AWS security assessment with Prowler, remediating N of M failed controls (X critical/high) and producing an executive report and 90-day roadmap with AI-assisted analysis.

## Clean-up
- Delete anything with ongoing cost. Keep CloudTrail + budget alert.
