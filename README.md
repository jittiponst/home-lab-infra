# Home Lab Infrastructure — Proxmox VE

Self-hosted virtualization lab running on a repurposed **Alienware 15 R3** laptop:
a single-node **Proxmox VE 9.2** host running **8 VMs and 2 LXC containers** for
security practice, self-hosted services, smart-home automation, and local AI
workloads. Remote access is exclusively through a **Tailscale (WireGuard) mesh —
no ports exposed to the internet**.

Every configuration in this repo is a sanitized export of the live `/etc/pve`
configs (credentials, keys, and email addresses removed), so the inventory below
reflects what was actually running on the host.

## Why I built it

- A safe playground for security practice and tooling, reachable only from my tailnet
- Self-hosted services I actually use: monitoring, a file server, smart home, AI experiments
- Hands-on practice with virtualization, storage, networking, remote access, and config management

## Highlights

- **Full single-node PVE deployment**: LVM-thin storage, bridged networking, golden
  templates, ISO library — all configs version-controlled here
- **10 guests, 6 workloads**: Grafana monitoring, file server (100 GB data volume),
  Home Assistant, AI stack (`omniroute` + `hindsight`, Hermes agent runtime),
  security lab (Kali), Windows testbeds (Win 7 / Win 11 with UEFI + vTPM)
- **Tailnet-only remote access** (Tailscale), SSH key auth, unprivileged containers
- **Deliberate overcommit**: ~41 GB of guest RAM on 16 GB physical, and ~1.8 TB
  thin-provisioned across a 512 GB NVMe — guests are started selectively

## Hardware

| Component | Spec |
|-----------|------|
| Machine | Alienware 15 R3 laptop (repurposed as a headless server) |
| CPU | Intel Core i7 HQ-series — 4 cores / 8 threads (x86-64-v2 + AES-NI) |
| RAM | 16 GB DDR4 |
| Storage | 512 GB NVMe (single disk, fully LVM) |
| Network | 1× GbE onboard (`enp6s0`); Wi-Fi unused in server role |

> **Sizing note**: guest RAM totals ~41 GB against 16 GB physical → the lab is
> overcommitted by design; heavy guests (Windows 11, the AI VMs) run one or two
> at a time. See [Lessons learned](docs/09-lessons-learned.md).

## Software stack

| Layer | Version |
|-------|---------|
| Proxmox VE | 9.2.21 (Debian 13 "trixie") |
| Kernel | 7.0.14-20-pve |
| qemu-server / QEMU | 9.2.10 / QEMU 11.0.3 |
| Tailscale | 1.104.5 |
| Container templates | Debian 13 standard 13.6-1 · Turnkey Fileserver 19.0-2 |

## Architecture

```mermaid
flowchart TB
    U["Your devices"] -->|"WireGuard - no inbound ports"| TS["Tailscale tailnet"]
    TS --> H
    subgraph LAN["Home LAN 192.168.1.0/24 - router .1"]
        subgraph H["Alienware 15 R3 - Proxmox VE 9.2 - 192.168.1.200"]
            B["vmbr0 bridge -> enp6s0"]
            B --> VM["VMs: kali / windows11 / windows7 / haos / ai-backbone / hermes-agent / hbcd-pe / debian-template"]
            B --> CT["LXC: pve-monitor Grafana (.201) / turnkeyFS (.20)"]
        end
    end
```

## Inventory

| ID | Guest | Type | OS / image | Role | vCPU | RAM | Disk |
|----|-------|------|------------|------|------|-----|------|
| 100 | hbcd-pe | VM | HBCD PE x64 | Rescue / recovery environment | 4 | 4 GB | 32 GB |
| 101 | kali | VM | Kali Linux 2026.2 | Security testing & practice | 4 | 6 GB | 50 GB |
| 102 | windows7 | VM | Windows 7 x64 (i440fx) | Legacy Windows testbed | 4 | 6 GB | 40 GB |
| 103 | windows11 | VM | Windows 11 24H2 (OVMF + vTPM) | Modern Windows testbed | 4 | 8 GB | 50 GB |
| 104 | debian-vm-13 | VM (template) | Debian 13 | Golden image for clones | 4 | 4 GB | 512 GB thin |
| 105 | ai-backbone | VM | Debian 13 | AI backbone: omniroute + hindsight | 4 | 4 GB | 512 GB thin |
| 106 | hermes-agent | VM | Debian 13 | Hermes agent runtime environment | 4 | 3.5 GB | 512 GB thin |
| 107 | haos | VM | Home Assistant OS (OVMF) | Smart-home automation | 2 | 3 GB | 32 GB |
| 108 | pve-monitor | LXC | Debian 13 | Grafana monitoring (static .201) | 2 | 2 GB | 16 GB |
| 109 | turnkeyFS | LXC | Turnkey Fileserver | File server + 100 GB data volume (.20) | 2 | 0.5 GB | 8 GB + 100 GB |

Counts: **8 VMs · 2 containers**. Per-guest write-ups:
[VMs](docs/05-virtual-machines.md) · [containers](docs/06-containers.md) ·
[workloads](docs/07-workloads.md) · raw configs: [`configs/guests/`](configs/guests/)

## Network & security posture

- Host bridge `vmbr0` on `enp6s0`, static **192.168.1.200/24** (gateway 192.168.1.1) —
  [`configs/network-interfaces`](configs/network-interfaces)
- Containers on static LAN IPs (.201, .20); VMs on DHCP from the router
- **Tailnet-only** remote access; SSH key auth only; no port forwarding anywhere
- Containers run **unprivileged**; guest NICs carry firewall flags —
  gaps and hardening plan in [docs/08](docs/08-security.md)

## Repository layout

```
configs/          sanitized exports of /etc/pve (storage, user, guests, network)
docs/             hardware, setup, storage, networking, guests, security, lessons
collect-stats.sh  run on a live host to refresh stats (qm/pct/tailscale/interfaces)
screenshots/      UI screenshots (added when the host is online)
```

The inventory above was reconstructed from exported PVE configs, so it stays
accurate while the host is powered down. `collect-stats.sh` regenerates live
numbers (`qm list`, `pct list`, `tailscale status`, interfaces, memory/disk)
whenever the lab is up.

## Verify the lab (commands I actually run)

```bash
qm list                          # virtual machines
pct list                         # containers
tailscale status                 # mesh peers
ip -br a                         # interfaces
pvesm status                     # storage pools
```

## Screenshots

`screenshots/` — add: `qm list`, `pct list`, `tailscale status`, and a network diagram.

---

Author: Jittipon Songtrai · [github.com/jittiponst](https://github.com/jittiponst)