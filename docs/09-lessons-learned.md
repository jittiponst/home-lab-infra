# 09 — Lessons learned

The honest part — what the lab taught me, and what I'd change on the rebuild.

## 1. Overcommit is a budget, not a vibe

~41 GB of guest RAM configured on 16 GB physical. It worked because heavy
guests were started selectively — but nothing *enforced* that. Next time:
a written RAM budget per workload, `onboot` only for light services, ballooning
and KSM watched, and Grafana alerts when the host swaps.

## 2. Thin provisioning needs eyes on it

~1.8 TB provisioned on a 512 GB NVMe is fine — right up until it isn't. I never
set an alert on `pvesm status` pool usage. A thin pool hitting 100% corrupts
guests. Fix: pve-exporter → Grafana (already running) with a pool-usage alert.

## 3. Backups were the biggest gap

`vzdump.cron` was empty for the lab's whole life. Configs in git are great, but
configs don't restore a database or a home directory. Rebuild plan:

- Weekly `vzdump` (snapshot mode) of the template, AI VMs, and both containers
- Push to offsite storage (restic → Backblaze B2 or a second disk)
- **Monthly restore drill** — an untested backup is a hope, not a backup

## 4. Version-control the configs (kept doing this)

Exporting `/etc/pve` into this repo made the lab reproducible, diffable, and
documentable — and it's what made this README accurate. Keep the habit: every
config change gets a commit message saying why.

## 5. Flat networking bites eventually

One bridge for Kali, Windows testbeds, Grafana, and the file server was fine
until I thought about what a compromised test guest could reach. VLANs from day
one on the rebuild ([08-security.md](08-security.md)).

## 6. Laptop-as-server: love the battery, respect the thermals

The built-in battery is a free UPS and the machine sips idle power — but a
2017 gaming laptop under 24/7 virtualization load needs thermal-paste
maintenance, sane power limits, and BIOS settings that never sleep on AC.
No IPMI means physical access for recovery — hence the HBCD PE rescue VM and
keeping a display cable in the drawer.

## 7. Write docs while building

Half of this repo exists because I wrote things down as I went (ISO inventory,
template workflow, IP plan). The other half exists because I *didn't* — backups,
firewall rules, and pool alerts were the things that lived only in my head, and
they're the things that slipped.