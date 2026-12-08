# 08 — Security posture

## What was in place

| Control | Detail |
|---------|--------|
| **Tailnet-only access** | Tailscale (WireGuard) mesh; **no port forwarding**, no inbound ports on the router — the lab presents nothing to the internet |
| **SSH key auth** | Named keys in `authorized_keys`; no password SSH (key material not in this repo) |
| **Single PAM admin** | One `root@pam` account for the web UI and host SSH ([user.cfg](../configs/pve/user.cfg), email redacted) — no user sprawl |
| **Unprivileged containers** | Both LXCs run unprivileged — container root ≠ host root |
| **Per-NIC firewall flags** | `firewall=1` set on guest NICs, ready for rulesets |
| **Secrets hygiene** | No keys, hashes, credentials, or Tailscale state in this repo — configs exported sanitized |

The tailnet-only model collapses the threat surface: no internet scan noise, no
exposed services, and every connection is authenticated WireGuard from a device
I own.

## Honest gaps

1. **PVE firewall had no rulesets** — NIC flags were set, but no
   datacenter/node/guest rule chains were ever defined. With tailnet-only access
   the practical risk was low, but defense-in-depth was missing.
2. **Flat L2** — Kali and the Windows testbeds shared one bridge with the file
   server and Grafana. A compromised test guest could reach services directly.
3. **Single shared admin** — one `root@pam` for everything; no 2FA on the PVE UI
   (the tailnet is the de facto second factor).
4. **No backups** — `vzdump.cron` was empty; configs were version-controlled but
   guest disks were not. The biggest gap (see
   [09-lessons-learned.md](09-lessons-learned.md)).
5. **DHCP addresses for VMs** — drift makes firewall rules and monitoring
   targets unreliable; containers had static IPs, VMs didn't.

## Hardening plan (what I'd do on the rebuild)

1. **PVE firewall rulesets**: datacenter-level default-deny inbound; allow only
   tailnet/bridge ranges to :8006, :22, and service ports; log everything.
2. **VLAN-segment the security lab**: Kali + Windows testbeds on an isolated
   VLAN with routing/firewall rules to the service VLAN; Grafana/file server on
   their own segment.
3. **Tailscale ACLs**: policy file restricting which tailnet devices can reach
   which guests (principle of least privilege inside the mesh).
4. **Backups + restore drills**: weekly `vzdump` of templates, AI VMs, and
   containers to offsite storage; monthly test restore (see lessons learned).
5. **Static addressing**: DHCP reservations (or PVE-side IPs) for every guest so
   firewall rules and dashboards have stable targets.
6. **Thin-pool + service monitoring in Grafana**: alerts on `local-lvm` usage,
   guest up/down, and backup job success — the monitoring stack already exists.