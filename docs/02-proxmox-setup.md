# 02 — Proxmox setup

## Installation

- **Proxmox VE 9.2.21** installed on Debian 13 ("trixie") using the official
  PVE installer on the laptop's NVMe
- Single node named **`lab`** (no cluster, no corosync) — a one-machine lab
- `/etc/hosts` maps `192.168.1.200 → lab.pve.local lab`
- Datacenter settings are minimal: [`configs/pve/datacenter.cfg`](../configs/pve/datacenter.cfg)
  (keyboard layout only)

## Package versions (from the host's dpkg state)

| Package | Version |
|---------|---------|
| pve-manager | 9.2.21 |
| qemu-server | 9.2.10 (QEMU 11.0.3) |
| kernel | 7.0.14-20-pve (7.0.2-6-pve retained as fallback) |
| ifupdown2 | installed (bridge/networking management) |
| tailscale | 1.104.5 |

## Authentication & access

- **PAM realm only** — a single `root@pam` account for the web UI (:8006) and SSH
  ([`configs/pve/user.cfg`](../configs/pve/user.cfg), email redacted)
- SSH uses **key authentication only**; the node's `authorized_keys` held named
  keys (key material itself is not part of this repo)
- Remote reachability comes from Tailscale, not from exposed ports —
  see [04-networking.md](04-networking.md) and [08-security.md](08-security.md)

## Guest lifecycle

Guests were created between **early October and November 2026** (timestamps are
still visible in each config's `meta: creation-qemu=...` line):

- VMs 100–103 (rescue, Kali, Win 7, Win 11): Oct 4–5, 2026
- Template 104 + AI VMs 105/106: Oct 5, 2026
- Home Assistant VM 107: Nov 8, 2026
- Containers 108/109 grew out of the Debian 13 and Turnkey templates

Workflow that emerged: build **104 (debian-vm-13)** once as a golden template,
then full-clone it for new Linux guests (105, 106) instead of reinstalling.

## Management commands I used daily

```bash
qm list / qm start 105 / qm stop 103     # VM control
pct list / pct start 108                 # container control
pvesm status                             # storage + thin pool usage
pveversion -v                            # package/kernel versions
journalctl -u pve-firewall -f            # firewall logs (when rules are set)
```