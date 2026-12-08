# 04 — Networking

## Host networking

From [`configs/network-interfaces`](../configs/network-interfaces) — a classic
PVE bridge setup, no VLANs or bonds:

```
iface enp6s0 inet manual          # physical NIC, no IP directly

auto vmbr0
iface vmbr0 inet static
    address 192.168.1.200/24      # host IP on the lab bridge
    gateway 192.168.1.1           # home router
    bridge-ports enp6s0
    bridge-stp off
    bridge-fd 0
```

- **`vmbr0`** bridges the onboard GbE port (`enp6s0`) to all guests
- Host IP: **192.168.1.200/24**; gateway/router: 192.168.1.1
- Wi-Fi adapter present but unused (wired only, for stability)

## Address plan

| Device | IP | Mode |
|--------|----|------|
| PVE host (`lab`) | 192.168.1.200 | static on vmbr0 |
| CT 108 pve-monitor (Grafana) | 192.168.1.201 | static (CT net0) |
| CT 109 turnkeyFS | 192.168.1.20 | static (CT net0) |
| VMs 100–107 | DHCP | from router 192.168.1.1 |
| Containers' DNS | 192.168.1.1 | router as nameserver |

## Remote access: Tailscale

- **Tailscale 1.104.5** installed on the host (`tailscaled` systemd service,
  default UDP port 41641)
- Access model: **tailnet-only** — the lab is reachable from my devices over the
  WireGuard mesh; **no port forwarding, no inbound ports on the router**
- The web UI (:8006) and SSH are reached through the tailnet, never the internet
- Tailscale state/keys are intentionally **not** part of this repo

## Gaps & improvements

- **Flat L2**: everything sits on one bridge — Kali and the Windows testbeds
  share the same segment as the file server and Grafana. Improvement: VLAN-aware
  bridge + per-guest VLAN tags, with the security lab isolated
  ([08-security.md](08-security.md))
- **DHCP for VMs**: addresses drift; improvement: static DHCP reservations or
  PVE IP addresses in each guest config
- **No subnet routing** from the tailnet into 192.168.1.0/24 was configured —
  the host itself is the only tailnet entry point (kept it that way for safety)