# Plan: Alfred → Proxmox VE host (Phase 1)

**Status:** Draft. **Nothing gets wiped until Christian confirms the backup and says go.**
**Target:** Proxmox VE 9.2 (latest x86 ISO, released May 21 2026, Debian 13 base). ([Proxmox downloads](https://proxmox.com/en/downloads/proxmox-virtual-environment/iso))
**Cost:** $0 software. Optional hardware: SATA SSD (💲 one-time), Ethernet cable.

## Hardware check (done)
| Requirement | Alfred | OK? |
|---|---|---|
| 64-bit CPU with VT-x | i7-3770, VT-x + EPT enabled | ✅ |
| RAM | 24 GB (Wazuh all-in-one alone wants 8 GB) | ✅ tight later |
| Disk | 500 GB HDD | ⚠️ works; SSD strongly recommended |
| Network | Intel 82579LM gigabit (unplugged); on Wi-Fi now | ⚠️ must go wired |
Source: [Proxmox system requirements](https://pve.proxmox.com/wiki/System_Requirements)

**Why wired:** Proxmox says avoid Wi-Fi as a hypervisor's only interface; access points reject bridged guest MACs and Wi-Fi adds latency. ([Proxmox WLAN](https://pve.proxmox.com/wiki/WLAN))

## Step 0: Decide (Sun Phase 0 block)
- [ ] Wipe Windows 10 fully vs. keep it (keeping = separate disk; not recommended on one 500 GB HDD)
- [ ] Buy SSD now or install on HDD and migrate later
- [ ] Ethernet run to router/switch available near Alfred?

## Step 1: Backup (before anything else)
- [ ] Copy anything wanted from Alfred (Documents, Desktop, Pictures, Security+ study material, browser bookmarks) to an external drive or cloud
- [ ] Export Wi-Fi/app license keys if needed
- [ ] Christian confirms "backup done, OK to wipe"

## Step 2: Installer USB (on Batman, 15 min)
- [ ] Download the Proxmox VE 9.2 ISO from proxmox.com; compare the SHA256 shown on the download page (`certutil -hashfile <iso> SHA256`)
- [ ] Write to an 8 GB+ USB with **Etcher**, or **Rufus in DD mode** (click "No" to the GRUB download prompt). ([Prepare installation media](https://pve.proxmox.com/wiki/Prepare_Installation_Media))

## Step 3: BIOS on Alfred (at the machine)
- [ ] Confirm Virtualization + VT for Direct I/O enabled
- [ ] Optional: Power Management → AC Recovery → Power On (survives outages)
- [ ] Boot from USB (F12 one-time boot menu on OptiPlex)

## Step 4: Install (30 min)
- [ ] Target disk: SSD if present (ext4 is fine; ZFS wants more RAM)
- [ ] Country/timezone: America/Chicago
- [ ] Strong root password + real email for alerts
- [ ] Management NIC: the Intel wired port; static IP outside DHCP range (record privately, not in Git)
- [ ] Hostname: role-based, e.g. `lab-hv01.home.arpa` (private)

## Step 5: Post-install (30 min)
- [ ] Browse to `https://<ip>:8006` from Batman on the LAN
- [ ] Switch to the no-subscription repo (free) and update; free use is fully supported without a subscription
- [ ] Create a non-root admin user + TOTP 2FA
- [ ] Upload an Ubuntu Server ISO, create first test VM (Phase 1 "done when")
- [ ] Never expose port 8006 to the internet; remote access comes in Phase 3 via Tailscale

## Evidence for the build log
Redacted screenshots: Proxmox summary page, first VM console, update output. Write-up in `entries/` with resume bullet.

## Open questions for Christian
1. OK to wipe Windows 10 on Alfred once backed up?
2. Buy a SATA SSD now (one-time 💲) or start on the HDD?
3. Can Alfred be wired to the router?
