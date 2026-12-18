# P0: Alfred, rebuild a 2012 tower into a lab-ready box

**Date:** 2026-12-11 to 2026-12-12 · **Machine:** Alfred · **Status:** Mostly done (post-restart Defender full scan pending) · **Time spent:** ~1 evening, remote

## Goal
Bring a dormant tower back to a patched, debloated, always-on state that I can manage remotely, and confirm it can serve as the future Proxmox host.

## What I built / changed
- **Hardware audit:** Dell OptiPlex 7010, Intel Core i7-3770 (4C/8T, Ivy Bridge), 24 GB DDR3-1600 (all 4 slots populated), 500 GB HDD. Confirmed VT-x + EPT (SLAT) supported and enabled in firmware.
- **Patching:** Windows 10 22H2 brought current through the October 2025 cumulative update (KB5066791), plus .NET updates, Malicious Software Removal Tool, and Defender definitions. Defender platform jumped from a 2022 build to 4.18.x.
- **Debloat:** removed 11 unneeded apps; flagged an unsigned auto-start program for review.
- **Always-on config:** High Performance power plan; AC sleep, hibernate-after, disk sleep, and USB selective suspend set to never; hibernation disabled; Windows Update active hours 6 AM to midnight so updates never reboot mid-task.
- **Remote management:** Claude desktop agent with a scoped working folder and auto-start at sign-in, so the box can be operated from a phone.

## Problems hit and how I solved them
| Problem | Root cause | Fix |
|---|---|---|
| Defender full scan stopped mid-run | Defender platform update replaced the engine during the scan | Re-run after restart |
| Agent would not survive a reboot | Startup shortcut needed explicit permission | Approved startup entry; agent now launches at sign-in |
| Wake-on-LAN not possible | Box is on Wi-Fi; Ethernet unplugged | Move to wired Ethernet before Proxmox (also required for clean bridging) |
| Windows 11 not an option | i7-3770 is not on the Windows 11 supported CPU list | Stay on Windows 10 with ESU short term; move to Proxmox (Linux) |

## Evidence
- `evidence/2026-12-11-alfred-cleanup/` (redacted screenshots: winver, Windows Update history, powercfg output, Defender status)

## Security notes
- Windows 10 support ended Oct 14, 2025. Extended Security Updates (ESU) bridge until the box is rebuilt on Proxmox.
- Unsigned auto-start binaries are a classic persistence spot; reviewed before removal rather than trusting it.
- In a client environment this maps to: asset inventory, patch compliance, attack-surface reduction, and documented baseline config.

## What AI did vs. what I did
Claude ran the inventory, updates, debloat, and power config remotely through a scoped agent and asked before every admin action and reboot. I approved elevation prompts, made the keep/remove calls, and verified results.

## Resume bullet
- Rehabilitated an end-of-life Windows 10 workstation into a remotely managed, fully patched lab host (24 GB, VT-x/EPT verified) using an AI agent with human-approved elevation, removing 11 unneeded apps and enforcing an always-on power and update policy.

## Next
- Defender full scan after restart
- Wire Ethernet; swap HDD for SSD
- P1: install Proxmox VE

## Sources
- Proxmox VE system requirements: https://pve.proxmox.com/wiki/System_Requirements
- Windows 10 end of support / ESU: https://learn.microsoft.com/en-us/windows/whats-new/extended-security-updates
- Windows 11 supported Intel processors: https://learn.microsoft.com/en-us/windows-hardware/design/minimum/supported/windows-11-supported-intel-processors
