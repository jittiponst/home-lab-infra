# 06 — LXC containers

Raw configs: [`configs/guests/lxc/`](../configs/guests/lxc/)

Both containers run **unprivileged** (`unprivileged: 1`) with `nesting=1`
(containerized workloads inside), Debian ostype, veth NICs on `vmbr0`.
App credentials that were once noted in config comments are redacted here.

## 108 — pve-monitor (Grafana)

| | |
|---|---|
| Role | Monitoring: Grafana dashboards for the lab and host metrics |
| Template | debian-13-standard 13.6-1 |
| Specs | 2 cores, 2 GB RAM (+512 MB swap), 16 GB rootfs |
| Network | static **192.168.1.201/24**, gateway/DNS 192.168.1.1 |
| Boot | **`onboot: 1`** — the only guest that starts automatically with the host |

Why a container: Grafana is a single service — an LXC starts in seconds, costs a
fraction of a VM's RAM (critical on a 16 GB host), and unprivileged mode keeps
the blast radius small. `onboot` makes monitoring the first thing back after a
reboot, so I always have dashboards when something else comes up.

## 109 — turnkeyFS (file server)

| | |
|---|---|
| Role | LAN file server (Turnkey Linux Fileserver appliance) |
| Template | debian-13-turnkey-fileserver 19.0-2 |
| Specs | 2 cores, 512 MB RAM (+512 MB swap), 8 GB rootfs |
| Data | **mp0: 100 GB** LVM-thin volume mounted at `/mnt/mydata`, flagged `backup=1` |
| Network | static **192.168.1.20/24** |

The appliance template gave file sharing (SMB-based) without assembling it by
hand. The dedicated 100 GB `mp0` volume separates *data* from *rootfs*: the
appliance can be rebuilt from its template in minutes while `/mnt/mydata`
survives — and it's the one volume I flagged for backup.

## Container vs VM choices in this lab

| Workload | Chosen tech | Why |
|----------|-------------|-----|
| Grafana, file server | LXC | light, fast, unprivileged is enough |
| Windows, HAOS, AI VMs, Kali | KVM | needs its own kernel / hardware virtualization (TPM, OVMF) / isolation |