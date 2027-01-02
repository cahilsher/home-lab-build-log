# Home Lab Build Log

A running record of my home security lab, built on computers I own with free and open source tools first. This is personal lab work, not job experience.

**Goal:** learn how security tools work by building, testing and documenting them.

**Where it stands:** Wazuh runs in a Hyper-V virtual machine, and my computers report to it. [Lab 2](entries/2026-12-31-powershell-detection.md), detecting encoded PowerShell commands, and [Lab 3](entries/2027-01-01-aws-baseline.md), securing an AWS account, are tested and written up. In [Lab 1](entries/2027-01-01-server-patching.md), patching is tested and written up, and the security settings are next.

## Roadmap

| Lab | What | My progress | Prepared by AI |
|---|---|---|---|
| Lab host and monitoring | Hyper-V on Windows, with Wazuh watching my computers | 🟢 Running | |
| 1. Vulnerabilities and settings | Scan a Windows Server test machine, fix, scan again | 🟡 [Patching tested](entries/2027-01-01-server-patching.md), settings next | Scripts AI-written, run in the lab |
| 2. Detection | Catch a harmless simulated PowerShell attack, then tune out a false alarm | 🟢 [Tested and written up](entries/2026-12-31-powershell-detection.md) | Rule and scripts AI-written, run in the lab |
| 3. Cloud security | Scan my own AWS account, fix it with Infrastructure as Code, scan again | 🟢 [Tested and written up](entries/2027-01-01-aws-baseline.md) | [Code](aws-baseline/) AI-written, run on my account |
| 4. AI-assisted triage | A local AI explains an alert, fixed rules set its priority, a person decides | ⚪ Not started | Draft tool, no AI connected |
| Network and remote access | Firewall, segmentation and VPN | ⚪ Not started | |

A lab counts as done only when its fix has been re-tested, the write-up is finished and I can explain it.

## Machines

Nicknames only.

| Nickname | Role | Notes |
|---|---|---|
| Lab | Lab host | Windows 11 Pro with Hyper-V |
| Alfred | Former lab host | Dell OptiPlex 7010 |
| Batman | Main desktop | Windows 11 |
| Robin | Light laptop | Windows 10 |
| Strix | Extra laptop | Windows 11 |
| Batgirl | Laptop | Windows 11 |

## Build log

| Date | Entry | Status |
|---|---|---|
| 2027-01-01 | [Patching a neglected Windows server: scan, fix, scan again](entries/2027-01-01-server-patching.md) | Patching tested |
| 2027-01-01 | [Securing an AWS account: scan, fix as code, scan again](entries/2027-01-01-aws-baseline.md) | Tested |
| 2026-12-31 | [Detecting encoded PowerShell commands](entries/2026-12-31-powershell-detection.md) | Tested |
| 2026-12-27 | [Wazuh went down after an update, and how it now recovers by itself](entries/2026-12-27-wazuh-outage.md) | Fixed and re-tested |
| 2026-12-11 | [Alfred: getting a 2012 tower lab-ready](entries/2026-12-11-alfred-cleanup.md) | Mostly done |

**Changed plans:** I first planned to replace Windows on Alfred with Proxmox VE, then ran the lab in VirtualBox. It now runs in Hyper-V on a newer machine. Older entries describe the setup at the time.

## Ground rules

- Attack tools run only against virtual machines I own, on an isolated lab network.
- No live malware. Safe test files and published attack simulations only.
- Dashboards and admin pages are never exposed to the internet.
- Free and open source first.
- Every change is checked against the [redaction checklist](docs/redaction-checklist.md) before it is committed.

## AI assistance

Claude wrote most of the scripts, tests and drafts so far, including this page, at my direction. Each write-up says what AI did and what I did.

## Tools

- **In use:** Wazuh, Hyper-V, Prowler, OpenTofu, Claude
- **Next:** Ollama
