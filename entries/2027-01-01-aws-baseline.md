# Securing an AWS account: scan, fix as code, scan again

**Date:** 2027-01-01 · **Where:** my own AWS account, with no servers or stored data · **Status:** Tested · **Tools:** Prowler 5.55.0, OpenTofu 1.13.13

This is personal, AI-assisted lab work, not job experience.

## Summary
A new cloud account works right away, but many of its safety settings are off. I scanned mine, applied eight fixes written as code, and scanned again.

| | Before | After |
|---|---|---|
| Failing, of the 118 checks judged in both scans | **77** | **61** |
| High-severity checks failing | 13 | 7 |
| Critical checks failing | 2 | 2 |
| Cost | | $0, on the AWS Free plan |

Nothing that passed before failed afterwards. The remaining critical and high findings each have a reason below.

**Why a company does this:** wrong settings are a common way cloud data gets exposed. Checking them continuously is called cloud security posture management (CSPM).

## What was done
1. **Locked the front door.** The root user has MFA and no access keys. Daily work uses a separate admin user with its own MFA and no access keys.
2. **Scanned before touching anything.** [Prowler](https://docs.prowler.com/) only reads settings. The "before" scan was taken after the admin user existed, so both scans cover the same users.
3. **Previewed, then applied.** The eight fixes are [OpenTofu code](../aws-baseline/). The preview showed 13 additions, no changes to existing items and no deletions, and the script was set to stop if it showed anything else.
4. **Checked the result** with a second scan. A second preview found nothing left to change.
5. **Broke one on purpose.** See below.

| Fix | Why it matters |
|---|---|
| Block public storage buckets across the account | Public buckets are a classic data leak |
| Record account activity in every region, with tamper checks | Shows who did what |
| Encrypt new disks by default | Nobody has to remember |
| Block public disk snapshots | Same idea as the bucket block |
| Require IMDSv2 on new servers | Makes it harder to steal a server's credentials |
| Remove every rule from the default security group | Nothing gets network access by accident |
| Turn on the external-access analyzer | Flags resources shared outside the account |
| Longer passwords with no reuse | Basic hygiene |

## Did the fixes really cause the change?
Sixteen checks went from fail to pass. Fourteen were the ones the fixes aimed at. One more passed as a side effect of the activity log. The last, about unused access to an AI service, isn't tied to any fix, so I don't claim it.

**Break test:** I turned disk encryption off through the code. The scan failed that check again. I turned it back on and AWS confirmed the setting.

| Disk encryption check | Result |
|---|---|
| Before | Fail |
| After the fix | Pass |
| Switched off on purpose | Fail |
| Restored | Setting confirmed on, not re-scanned |

**The number that looks worse:** counting every check, failures only went from 77 to 72. The new log bucket brought 11 failing checks of its own, none critical or high, such as copying logs to a second region. Comparing only the checks judged in both scans is fairer, but both numbers belong here.

## What still fails, and why
| Severity | Finding | Decision |
|---|---|---|
| Critical | Root has no *hardware* MFA | It has MFA, but not a physical security key. Worth buying for an account that holds real data |
| Critical | A full-administrator policy is in use | One person runs this account. A team would get smaller roles and temporary credentials |
| High | A group grants administrator access | Same reason |
| High | Root was used recently | It was needed for setup, and is now set aside |
| High | The default network filter allows all traffic | No servers exist. To fix before the first one |
| High | Default subnets hand out public addresses | No servers exist. To fix before the first one |
| High | No organization-wide configuration collector | Needs AWS Organizations, which ends the Free plan |
| High | No organization policy limiting regions | Same reason |
| High | Glue connection passwords aren't encrypted | The service isn't used |

## Limits
- One region was scanned, and the per-region fixes cover only that region. The activity log covers all of them.
- The account is empty. Real ones have workloads that a fix can break, so each change would need an owner and a test.
- Prowler checks settings. It doesn't look for an attacker.
- The fixes were applied once by hand. Nothing yet watches for settings drifting back.

## At a larger company
The same scan runs on a schedule across every account, findings go to the team that owns them, and fixes go through code review. Organization policies stop people from switching the protections off.

## What AI did and what I did
Claude chose the fixes, wrote the code and the comparison script, and ran the scans and fixes through my browser. I set up the account, its passwords and both MFA devices, and approved the eight fixes before they were applied.

## Next
Run the scan on a schedule, so a setting that drifts is noticed without anyone looking.

## Sources
- [AWS security best practices in IAM](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)
- [Root user best practices, AWS](https://docs.aws.amazon.com/IAM/latest/UserGuide/root-user-best-practices.html)
- [AWS Free plan terms](https://docs.aws.amazon.com/awsaccountbilling/latest/aboutv2/free-tier-plans.html)
- [Running Prowler in CloudShell](https://docs.prowler.com/user-guide/providers/aws/cloudshell)
