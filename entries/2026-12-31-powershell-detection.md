# Detecting encoded PowerShell commands: writing, testing and tuning a rule

**Date:** 2026-12-31 · **Machine:** `lab-target`, a disposable Windows Server 2022 virtual machine · **Status:** Tested · **Monitoring:** Wazuh 5.0.0

This is personal, AI-assisted lab work, not job experience.

## Problem
Attackers like PowerShell because it's already on every Windows PC. A common trick is to pass it an *encoded* command, so that anyone reading the log sees scrambled text ([MITRE ATT&CK T1059.001](https://attack.mitre.org/techniques/T1059/001/)).

I ran a harmless version of that attack. The process event (Windows 4688) reached my monitoring system, Wazuh, 5.2 seconds after I ran the command, and the PowerShell log (event 4104) showed the text decoded. **No bundled rule raised an alert for it in my tested setup.** Recording something isn't the same as noticing it.

**Why a company does this:** blocking PowerShell outright would break normal admin work, so security teams need to spot bad use of it without burying analysts in false alarms. This work is called detection engineering.

## What was built
1. **A closed test machine.** A Hyper-V access list on the host allowed its connection to the monitoring server's agent port and blocked the other connections I tested. The filter sits on the host, outside the machine. A fully separate network would be a stronger wall, but it needs changes to the monitoring server. It would be required before testing anything that spreads.
2. **Better logs.** I turned on process auditing with command lines ([event 4688](https://learn.microsoft.com/en-us/windows/security/threat-protection/auditing/event-4688)) and script block logging ([event 4104](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_logging?view=powershell-5.1)).
3. **A detection rule** in Wazuh 5.0's Sigma-style YAML format. A detector in the Wazuh indexer runs it every minute against stored events and creates a *finding* (Wazuh's word for an alert). It raises one when a program starts, it's PowerShell, and it was given the encoded switch in any spelling.
4. **Six harmless test commands:** three disguised attacks, one normal admin command that looks like one, one ordinary command, and one that the rule is known to miss.

## Results
"Not run" means that command wasn't run against that version.

| Test command | Before the rule | Version 1 | Version 3 |
|---|---|---|---|
| Attack, full switch | No finding | Caught | Caught, 53 s |
| Attack, short switch | Not run | Caught | Caught, 30 s |
| Attack, slash switch | Not run | Caught | Caught, 79 s |
| Normal encoded admin command | Not run | False alarm | Quiet |
| Ordinary command | Not run | Quiet | Quiet |
| Attack hidden inside a script (known gap) | Not run | Missed | Missed |

Version 2 isn't in the table: it passed Wazuh's log test but was never run live.

**Timing:** the seconds run from executing the command to the finding being visible, checked every 3 seconds, so each can read a few seconds high. The table shows one run of each command per version. The control test below added two more runs of the full-switch attack. Version 1's finding times weren't measured.

**Is the rule really what catches it?** This was a separate control test, after the runs in the table. I turned off the rule's detector, the scheduled job that runs it. The rule itself stayed loaded. The full-switch attack then raised no finding. With the detector on again, a new run of the same attack raised one finding after 43 seconds. The detector didn't go back and flag the run it had missed. At work, someone would have to search that gap by hand.

**What did the isolation test show?** Before closing it, the internet answered, which shows that the test can fail. Afterwards, of the connections tested, only the monitoring port answered, while the same blocked addresses still answered from the host. This covers the traffic I tested, not every possible path. The test passed before each group of attacks, but no fresh result was saved for the one run with the rule off.

## Issues and outcomes
| Issue | Cause | Outcome |
|---|---|---|
| Version 1 flagged a normal admin command | Admin tools encode commands too | Exempted that one approved command |
| Version 2's exemption could be abused | It looked for the approved text anywhere in the command, so an attacker could add it to a real attack | Version 3 exempts only the exact, whole command line, including the program's folder |
| The machine's setup script sat for about 48 minutes | Not known. It continued at about the time its window was opened | Unresolved |

Version 2's weakness was found by testing an edited copy of a recorded attack, before the live re-test.

## Limits
- One test machine and very few runs per version. That shows the rule works here, not how it does across a company.
- A command that decodes *inside* the script gets past this rule. Windows recorded it in the PowerShell log (event 4104), so a second rule could catch it.
- A renamed copy of PowerShell should get past it too. That wasn't run live.
- The alert time is mostly waiting: the detector runs once a minute.

## At a larger company
Rules live in version control and are tested automatically before release (*detection as code*). Exemptions are usually tied to signed scripts instead of exact text, because a list of exact commands doesn't scale. Network isolation is done with microsegmentation or cloud security groups.

## What AI did and what I did
Claude designed the lab, wrote the scripts and the rule, loaded them into Wazuh and collected the numbers. It also made and then found the version 2 mistake. I approved each change to the monitoring server, set up the machine's sign-in, and ran the isolation tests and all the simulated attacks.

## Next
A second rule for event 4104, to catch the attack that hides inside the script.

## Sources
- The attack command: [Atomic Red Team](https://github.com/redcanaryco/atomic-red-team/blob/master/atomics/T1059.001/T1059.001.yaml), MIT license, Red Canary
- [Command line auditing, Microsoft](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/component-updates/command-line-process-auditing)
- [Hyper-V port access lists, Microsoft](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/create-security-policies-extended-port-access-control-lists)
- [Rules in Wazuh 5.x, migration guide](https://github.com/wazuh/wazuh/blob/main/docs/guide/migration/rules-4x-to-5x.md)
- [Custom rules, Wazuh](https://documentation.wazuh.com/current/user-manual/ruleset/rules/custom.html)
- Rule patterns build on [adampielak/wazuh5-homelab-ruleset](https://github.com/adampielak/wazuh5-homelab-ruleset) and [jj-scoll/wazuh-detection-as-code](https://github.com/jj-scoll/wazuh-detection-as-code)
