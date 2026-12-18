# Home Lab Build Log

A running, evidence-backed record of my home lab: hypervisor, segmented network, SIEM, isolated attack range, and AI-assisted security tooling. Every phase ends with something working, a write-up, and a resume bullet.

**Goal:** build the hands-on cloud and security engineering portfolio behind a move into cybersecurity cloud consulting.

## Roadmap

| Phase | What | Status |
|---|---|---|
| P0 | Decisions: hardware inventory, budget, domain, this repo | 🟡 In progress |
| P1 | Proxmox VE hypervisor | ⚪ Planned |
| P2 | OPNsense firewall + VLAN segmentation (MGMT / SERVICES / DEV / LAB) | ⚪ Planned |
| P3 | Secure remote access (Tailscale, then WireGuard) | ⚪ Planned |
| P4 | Public resume site on Cloudflare Pages, built from Git | ⚪ Planned |
| P5 | Domain email with SPF / DKIM / DMARC | ⚪ Planned |
| P6 | Dev workspace VM (code-server over VPN) | ⚪ Planned |
| P7 | Wazuh SIEM + XDR | ⚪ Planned |
| P8 | Isolated red team range (Kali, Atomic Red Team, Caldera, RMM-abuse lab) | ⚪ Planned |
| P9 | AI security agents (alert triage, detection drafting) with human approval | ⚪ Planned |
| P10 | Business layer: services page, auto-posted project log | ⚪ Planned |

## Machines

Nicknames only. No IPs, hostnames, serials, or network details are published here.

| Nickname | Role | Notes |
|---|---|---|
| Batman | Main desktop / admin workstation | |
| Robin | Mobile laptop | Tuned for long sessions on battery |
| Alfred | Lab tower, future Proxmox host | Dell OptiPlex 7010, i7-3770 (VT-x + EPT), 24 GB DDR3 |

## Build log

| Date | Entry | Phase |
|---|---|---|
| 2026-12-11 | [Alfred: rebuild a 2012 tower into a lab-ready box](entries/2026-12-11-alfred-cleanup.md) | P0 |
| — | [Plan: stand out to recruiters](docs/recruiter-wow-plan.md) | — |
| — | [Runbook: AWS security assessment with Prowler](docs/aws-prowler-assessment-runbook.md) | Cloud |
| — | [Plan: Alfred → Proxmox VE](docs/alfred-proxmox-install-plan.md) | P1 |
| 2026-12-12 | [Robin: performance and battery tuning](entries/2026-12-12-robin-tuning.md) (in progress) | P0 |

New entry: copy [templates/phase-writeup.md](templates/phase-writeup.md) to `entries/YYYY-MM-DD-short-name.md`.

## Ground rules

- Offensive tools only touch machines I own inside the isolated LAB segment, or targets I am explicitly authorized on.
- Free and open source first. Recurring costs are flagged.
- Redact before commit: no secrets, keys, IPs, internal hostnames, MACs, serials, account IDs, or personal info. Screenshots get cropped/blurred first. See [docs/redaction-checklist.md](docs/redaction-checklist.md).

## Stack

Proxmox VE · OPNsense · Tailscale / WireGuard · Cloudflare Pages + Tunnel · Wazuh · Kali · MITRE Caldera · Atomic Red Team · Prowler · Claude (AI-assisted analysis)
