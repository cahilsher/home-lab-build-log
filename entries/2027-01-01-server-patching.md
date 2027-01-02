# Patching a neglected Windows server: scan, fix, scan again

**Date:** 2027-01-01 · **Machine:** `lab-server`, a disposable Windows Server 2022 virtual machine · **Status:** Patching tested, settings not fixed yet · **Monitoring:** Wazuh 5.0.0

This is personal, AI-assisted lab work, not job experience.

## Problem
A server that nobody has updated for years collects publicly known flaws, and attackers use some of them. I built a Windows Server 2022 machine from an installation image dating from March 2022, held its updates, and asked two questions:

1. Does patching really remove the flaws, and can I prove it?
2. Can I trust my scanner when it says zero?

**Why a company does this:** security teams have to show that a fix worked, not just that it was installed. Scanning again and comparing is called *remediation validation*.

## What was done
1. **Baseline.** I saved two scans an hour apart. They were identical, so a later drop can be credited to the patch.
2. **Rollback plan.** The virtual machine was saved as a checkpoint before any change.
3. **Patching in the required order.** The newest update [needs a July 2025 or later update first](https://support.microsoft.com/help/5143584), so it took two steps, KB5062572 and then KB5143584. The files came from Microsoft's Update Catalog, and their hashes and signatures were checked.
4. **Unattended run.** A script installed each update, restarted only that server, and was built to stop at the first failure.
5. **Second source.** Every count was compared with [Microsoft's own security update data](https://msrc.microsoft.com/update-guide), not only with the scanner.
6. **Scanned again.** Two scans after the patching were also identical.

## Results

| | Before | After update 1 | After update 2 |
|---|---|---|---|
| Windows build | 20348.587 | 20348.3932 | 20348.6019 |
| Flaws found by Wazuh | 5,253 | 4,173 | **0** |
| Critical / high, by Wazuh | 165 / 3,699 | Not exported | **0 / 0** |
| Missing fixes, by Microsoft's data | 6,268 | 4,217 | **0** |
| Missing fixes for flaws known to be exploited | 96 | 21 | **0** |
| Security settings checks failed (CIS) | 262 of 359 | Not compared | 262 of 359 |

The updates took 16 and 18 minutes, plus two restarts of about 2 minutes each. Afterwards Windows activation, Defender, the firewall, the monitoring agent and the network blocks all passed their checks.

**How "missing" is counted:** unique CVE numbers in Microsoft's monthly releases from March 2022 to December 2026 whose fix is newer than the installed Windows build. Missing a fix doesn't prove that a flaw can be exploited on this machine. "Known to be exploited" means listed in [CISA's catalog](https://www.cisa.gov/known-exploited-vulnerabilities-catalog).

## What I learned
**The scanner missed about one fix in six.** Of the 6,268 fixes in Microsoft's data, Wazuh didn't report 1,017 (16%), mostly from 2022 and 2023. These are *false negatives*. For the ones checked, the public flaw database (NVD) had no "fixed in" version, which is the likely cause, but I haven't proven it. A zero from one scanner isn't proof, so I also check the Windows build number against Microsoft's data.

**Patching isn't hardening.** The server still failed 262 of 359 settings checks after patching, the same number as before. Fixing flaws and tightening settings are separate jobs, and companies run them as separate programs.

## Limits
- One test machine with no applications or users on it. A real server needs testing with its applications first.
- .NET Framework has its own update, which wasn't installed or counted.
- Going back to the checkpoint wasn't tested.
- Wazuh reported two flaws that the Microsoft comparison didn't list. I haven't looked into why.

## At a larger company
Updates go out in rings: a few test machines first, then more, inside a maintenance window and with a rollback plan. Tools such as Intune, Configuration Manager or Ansible do the installing, and a second data source confirms the result.

## What AI did and what I did
Claude planned the lab, wrote the build and patching scripts, ran the scans and comparisons, and drafted this page. I approved the build and the patching, set up the server's sign-in, enrolled the monitoring agent and started the patching run.

## Next
Fix the failed security settings, then scan those again.

## Sources
- [December 2026 update for Windows Server 2022, Microsoft](https://support.microsoft.com/help/5143584)
- [Security Update Guide, Microsoft](https://msrc.microsoft.com/update-guide)
- [How vulnerability detection works, Wazuh](https://documentation.wazuh.com/current/user-manual/capabilities/vulnerability-detection/how-it-works.html)
- [Known Exploited Vulnerabilities, CISA](https://www.cisa.gov/known-exploited-vulnerabilities-catalog)
