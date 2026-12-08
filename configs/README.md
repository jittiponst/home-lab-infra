# Configs — sanitized exports

Exports of the live Proxmox configuration (`/etc/pve` + `/etc/network/interfaces`)
with all sensitive material removed:

| Redacted | Where it would have been |
|----------|--------------------------|
| Container application credentials | comment lines in `guests/lxc/108-*.conf`, `guests/lxc/109-*.conf` |
| Admin email address | `pve/user.cfg` |
| Private keys, password hashes, Tailscale state | never exported |

MAC addresses, UUIDs, and private-range IPs are kept as-is — they are not secrets
and make the exports realistic and directly reusable.

## Mapping to the live host

| Here | On the host |
|------|-------------|
| `pve/storage.cfg` | `/etc/pve/storage.cfg` |
| `pve/user.cfg` | `/etc/pve/user.cfg` |
| `pve/datacenter.cfg` | `/etc/pve/datacenter.cfg` |
| `pve/vzdump.cron` | `/etc/pve/vzdump.cron` |
| `guests/qemu/NNN-name.conf` | `/etc/pve/nodes/lab/qemu-server/NNN.conf` |
| `guests/lxc/NNN-name.conf` | `/etc/pve/nodes/lab/lxc/NNN.conf` |
| `network-interfaces` | `/etc/network/interfaces` |

## Reusing these configs on a rebuilt host

1. Place the `pve/` files under `/etc/pve/` and the guest configs under
   `/etc/pve/nodes/<node>/qemu-server|lxc/` (pmxcfs picks them up).
2. Recreate storage: VG `pve` with `root` + `swap` LVs and the `data` thin pool
   (`pvesm`/`lvcreate`), and the `local` dir storage at `/var/lib/vz`.
3. Copy the ISOs and templates listed in [docs/03-storage.md](../docs/03-storage.md)
   into `/var/lib/vz/template/iso` and `/var/lib/vz/template/cache`.
4. Apply `network-interfaces` as `/etc/network/interfaces` (adjust the address if
   the LAN subnet changed).
5. Guest disks are LVM-thin volumes (`local-lvm:vm-<id>-disk-N`) — recreate them
   empty and rebuild from templates/ISOs, or restore from backups if you set
   them up (see [docs/09-lessons-learned.md](../docs/09-lessons-learned.md)).