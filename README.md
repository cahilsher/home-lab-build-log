# Home Lab Build Log

A running record of my home security lab, built on computers I own with free and open source tools first. This is personal lab work, not job experience.

**Goal:** learn how security tools work by building, testing and documenting them.

**Where it stands:** Wazuh is running in a virtual machine and four of my computers report to it. No lab has been finished yet. Detection tests, fixes and re-tests are still ahead.

## Roadmap

| Area | What | Status |
|---|---|---|
| Lab host | VirtualBox virtual machines on Windows | 🟡 In use |
| Security monitoring | Wazuh, with four computers reporting | 🟡 Running, not yet tested |
| Patching baseline | Vulnerability counts before and after updates | 🟡 In progress |
| Detection | One safe attack simulation on an isolated virtual machine, caught in Wazuh | ⚪ Planned |
| Cloud security | Prowler assessment of my own empty AWS account | ⚪ Planned |
| AI-assisted triage | Alert explanations and suggested next steps, with human approval | ⚪ Planned |
| Network and remote access | Firewall, segmentation and VPN | ⚪ Planned |

A lab counts as done only when its fix has been re-tested and the write-up is finished.

## Machines

Nicknames only.

| Nickname | Role | Notes |
|---|---|---|
| Alfred | Lab host | Dell OptiPlex 7010, i7-3770, 24 GB RAM, Windows 10 |
| Batman | Main desktop | Windows 11 |
| Robin | Light laptop | Windows 10 |
| Strix | Extra laptop | Windows 11 |

## Build log

| Date | Entry | Status |
|---|---|---|
| 2026-12-11 | [Alfred: getting a 2012 tower lab-ready](entries/2026-12-11-alfred-cleanup.md) | Mostly done |
| 2026-12-12 | [Robin: performance and battery tuning](entries/2026-12-12-robin-tuning.md) | In progress |
| Not started | [Runbook: AWS security assessment with Prowler](docs/aws-prowler-assessment-runbook.md) | Planned |

**Changed plan:** I first planned to replace Windows on Alfred with Proxmox VE. The lab now runs in VirtualBox on Windows instead. Older entries may still mention the Proxmox plan.

## Ground rules

- Attack tools run only against virtual machines I own, on an isolated lab network.
- No live malware. Safe test files and published attack simulations only.
- Dashboards and admin pages are never exposed to the internet.
- Free and open source first.
- Every change is checked against the [redaction checklist](docs/redaction-checklist.md) before it is committed.

## AI assistance

Claude helps with research, scripts, configuration and drafting, including this page. Each write-up says what AI did and what I did.

## Tools

- **In use:** Wazuh, VirtualBox, Claude
- **Planned:** Prowler, Atomic Red Team
