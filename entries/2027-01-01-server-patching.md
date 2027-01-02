# Patching and hardening a neglected Windows server: scan, fix, scan again

**Date:** 2027-01-01, settings added 2027-01-02 · **Machine:** `lab-server`, a disposable Windows Server 2022 virtual machine · **Status:** Tested · **Monitoring:** Wazuh 5.0.0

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
7. **Rollback test.** I went back to the unpatched checkpoint, checked that it worked, and returned to the patched one.
8. **Hardening.** A script fixed the failed settings checks that are safe on a standalone server, after recording every old value. Its undo put every old value back before the changes were applied for good.

## Results

| | Before | After update 1 | After update 2 | After hardening |
|---|---|---|---|---|
| Windows build | 20348.587 | 20348.3932 | 20348.6019 | 20348.6019 |
| Flaws found by Wazuh | 5,253 | 4,173 | **0** | **0** |
| Critical / high, by Wazuh | 165 / 3,699 | Not exported | **0 / 0** | **0 / 0** |
| Missing fixes, by Microsoft's data | 6,268 | 4,217 | **0** | Same build |
| Missing fixes for flaws known to be exploited | 96 | 21 | **0** | Same build |
| Security settings checks passed (CIS) | 97 of 359 | Not compared | 97 of 359 | **304 of 359** |

The updates took 16 and 18 minutes, plus two restarts of about 2 minutes each. Afterwards Windows activation, Defender, the firewall, the monitoring agent and the network blocks all passed their checks.

The rollback took under a minute each way. Hardening fixed 207 checks and none got worse.

**How "missing" is counted:** unique CVE numbers in Microsoft's monthly releases from March 2022 to December 2026 whose fix is newer than the installed Windows build. Missing a fix doesn't prove that a flaw can be exploited on this machine. "Known to be exploited" means listed in [CISA's catalog](https://www.cisa.gov/known-exploited-vulnerabilities-catalog).

## What I learned
**The scanner missed about one fix in six.** Of the 6,268 fixes in Microsoft's data, Wazuh didn't report 1,017 (16%), mostly from 2022 and 2023. These are *false negatives*. For the ones checked, the public flaw database (NVD) had no "fixed in" version, which is the likely cause, but I haven't proven it. A zero from one scanner isn't proof, so I also check the Windows build number against Microsoft's data.

**Patching isn't hardening.** Patching removed the reported flaws but left the settings score unchanged at 97 of 359. Hardening raised it to 304. They are separate jobs, and companies run them as separate programs.

**Passing every check isn't the goal.** 55 checks still fail on purpose. 29 need a company domain, 7 are locked by firmware or need hardware features I haven't confirmed, and 19 could affect sign-in, remote management, activation or the held updates, or weren't worth doing here. Each has a written reason. Companies call that a *documented exception* or *risk acceptance*.

## Limits
- One test machine with no applications or users on it. A real server needs testing with its applications first.
- .NET Framework has its own update, which wasn't installed or counted.
- The hardening undo wasn't tested across a restart.
- The second settings scan most likely repeats the first one's results, because Wazuh rechecks settings about every 12 hours. A separate check confirmed all 224 changed settings after a restart.
- A passed check means the setting is in place. No attack was tried against it.
- Wazuh reported two flaws that the Microsoft comparison didn't list. I haven't looked into why.

## At a larger company
Updates go out in rings: a few test machines first, then more, inside a maintenance window and with a rollback plan. Tools such as Intune, Configuration Manager or Ansible do the installing, and a second data source confirms the result.

## What AI did and what I did
Claude planned the lab, wrote the build, patching and hardening scripts, ran the scans and comparisons, and drafted this page. I approved the build, the patching and the hardening, set up the server's sign-in, enrolled the monitoring agent, started both runs and confirmed that I could still sign in afterwards.

## Next
Use this machine to test removing out-of-support .NET versions before doing it on a real computer.

## Sources
- [December 2026 update for Windows Server 2022, Microsoft](https://support.microsoft.com/help/5143584)
- [Security Update Guide, Microsoft](https://msrc.microsoft.com/update-guide)
- [How vulnerability detection works, Wazuh](https://documentation.wazuh.com/current/user-manual/capabilities/vulnerability-detection/how-it-works.html)
- [Known Exploited Vulnerabilities, CISA](https://www.cisa.gov/known-exploited-vulnerabilities-catalog)
