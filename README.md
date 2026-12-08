# Home Lab Infrastructure — Proxmox VE + Tailscale

My self-hosted virtualization lab in Bangkok: a Proxmox VE host running Linux VMs
and containers for security practice, isolated study of vulnerable targets,
self-hosted services, and local LLM serving. Everything is reachable only through
a Tailscale (WireGuard) mesh — **no ports exposed to the internet**.

> 📌 Inventory numbers below are marked ⟨fill⟩ — they come from running
> `collect-stats.sh` on the host (the lab was offline when this README was first
> written). The script prints exactly the numbers the tables need.

## Why I built it

- A safe, isolated playground for studying vulnerable targets and security tooling
- Self-hosted services I actually use (dev tools, local LLM serving)
- Hands-on practice with virtualization, networking, backups, and remote access

## Architecture

```
Internet ──✕  (no inbound ports, no port forwarding)
             │
        Tailscale mesh (WireGuard, tailnet-only)
             │
    ┌────────┴──────────  Proxmox VE host  ⟨fill: CPU / RAM / disk⟩
    │
    ├─ Ubuntu lab VM/CT ⟨fill: name, role⟩  (tailnet IP 100.x.y.z — internal)
    ├─ vulnerable-target VMs ⟨fill: which, on isolated bridge?⟩
    ├─ self-hosted service VMs/CTs ⟨fill: which services⟩
    └─ subnet routing → LAN 192.168.1.0/24 ⟨fill: enabled? which subnet?⟩
```

## Inventory

Run `./collect-stats.sh` on the Proxmox host and paste the output, then fill:

| Guest ⟨fill⟩ | Type (VM/CT) | OS | Role | Tailnet reachable |
|--------------|--------------|----|------|-------------------|
| ⟨fill⟩ | ⟨fill⟩ | ⟨fill⟩ | ⟨fill⟩ | yes/no |

Counts: **⟨fill⟩ VMs · ⟨fill⟩ containers · ⟨fill⟩ tailnet peers** (from `collect-stats.sh`).

## Network & security posture

- Tailnet-only access; SSH key auth only; **no port forwarding anywhere**
- Subnet routing ⟨fill: enabled — reaches 192.168.1.0/24 from inside the tailnet⟩
- Vulnerable targets kept on an isolated bridge/VLAN with no route to the main LAN ⟨fill⟩
- Backups: ⟨fill: what is backed up, how often, where it goes⟩

## Verify the lab (commands I actually run)

```bash
qm list            # virtual machines
pct list           # containers
tailscale status   # mesh peers
ip -br a           # interfaces
```

## Screenshots

`screenshots/` — add: `qm list`, `pct list`, `tailscale status`, and a network diagram.

---

Author: Jittipon Songtrai · [github.com/jittiponst](https://github.com/jittiponst)
