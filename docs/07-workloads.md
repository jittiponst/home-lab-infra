# 07 — Workloads & services

What actually ran on the lab, and where.

## AI stack

- **ai-backbone (VM 105)** — runs **omniroute** and **hindsight**, the two
  services that form my AI backbone: routing/orchestration for AI requests and
  the supporting service layer around them. Self-hosted so experiments stay on
  hardware I control, reachable only from the tailnet.
- **hermes-agent (VM 106)** — a **dedicated runtime environment for the Hermes
  agent**. Isolated on its own VM so agent packages, sandboxes, and breakage
  never interfere with the backbone services.

Both guests are Debian 13 clones of the 104 template with 512 GB thin disks —
room to pull models, datasets, and agent environments without resizing.

## Monitoring

- **Grafana** in LXC 108 (pve-monitor, 192.168.1.201) — dashboards for the lab:
  host resources and guest status. First guest back after a reboot (`onboot`).

## File server

- **Turnkey Linux Fileserver** in LXC 109 (turnkeyFS, 192.168.1.20) — SMB file
  sharing on the LAN, backed by a dedicated **100 GB** data volume at
  `/mnt/mydata` (the one volume flagged `backup=1`).

## Smart home

- **Home Assistant OS** in VM 107 (OVMF/q35, serial console) — home automation
  hub; right-sized at 2 cores / 3 GB / 32 GB.

## Security practice

- **Kali Linux** (VM 101) — the attack side: tooling for learning network and
  web security in a legal, isolated environment.
- **Windows 7** (VM 102) and **Windows 11** (VM 103) — testbeds for legacy and
  modern Windows behavior, software compatibility, and (for Kali practice)
  target machines.
- Containment: everything is reachable only through the tailnet — nothing is
  published to the internet ([08-security.md](08-security.md)).

## Rescue

- **HBCD PE** (VM 100) — bootable Windows Preinstallation Environment on demand:
  partitioning, recovery tools, disk imaging, without pulling the lab down.

## Operations habits

- Heavy guests (103, 105, 106) started on demand; light services (108, 109)
  always on — the 16 GB RAM budget forces the discipline
- All guest configs exported to this repo ([`configs/`](../configs/)) so the
  lab's state is documented and diffable