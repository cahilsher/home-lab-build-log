# AWS baseline: eight safety settings as code

The code behind [this write-up](../entries/2027-01-01-aws-baseline.md). Claude wrote it, and it was run once on my own empty AWS account. Read the plan before you apply it to yours.

| File | What it does |
|---|---|
| `*.tf` | The eight fixes, for OpenTofu or Terraform. Each has its own on/off switch in `variables.tf` |
| `setup-cloudshell.sh` | Installs OpenTofu and Prowler in AWS CloudShell. Changes nothing in the account |
| `scan.sh` | Read-only Prowler scan, saved under a plain name |
| `compare_prowler.py` | Compares two scans, leaving out account IDs and resource names |

```bash
bash setup-cloudshell.sh && source /tmp/lab3-tools/env
bash scan.sh before
read -rs TF_VAR_account_id && export TF_VAR_account_id   # your account number, not shown
tofu init && tofu plan
tofu apply
bash scan.sh after
python3 compare_prowler.py ~/lab3-results/before.csv ~/lab3-results/after.csv --out ~/lab3-results/summary
```

**Before you apply**
- It empties the default security group. Anything using that group loses network access, and turning the fix off doesn't bring the old rules back.
- If the account already has a CloudTrail trail, a second copy of the same events [is billed](https://aws.amazon.com/cloudtrail/pricing/). Switch `cloudtrail` off.
- `tofu destroy` also deletes the log bucket and its logs. That suits a lab, not a real account.
- The state file holds account details. Never commit it.
