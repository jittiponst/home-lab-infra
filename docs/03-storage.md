# 03 — Storage

## Layout

One 512 GB NVMe, fully LVM (partition details in [01-hardware.md](01-hardware.md)).
Inside VG `pve`:

| Volume | Size | Type | Purpose |
|--------|------|------|---------|
| `root` | 96 GB | thick, ext4 | Host OS (`/`) |
| `swap` | 8 GB | thick | Swap |
| `data` | ~400 GB | **LVM thin pool** | Every guest disk (`local-lvm`) |

## PVE storage definitions

[`configs/pve/storage.cfg`](../configs/pve/storage.cfg) defines two storages:

```
dir: local                      # /var/lib/vz — ISOs, templates, backups, imports
lvmthin: local-lvm              # thin pool "data" in VG "pve" — guest disks
    thinpool data
    vgname pve
    content rootdir,images
```

- **`local` (dir)** holds the ISO library and container templates
- **`local-lvm` (LVM-thin)** holds all VM disks (`vm-<id>-disk-N`) and container
  rootfs/data volumes

## Thin provisioning in practice

Provisioned guest disks total **~1.8 TB** on a **512 GB** disk — safe only
because thin provisioning allocates on write:

| Guest | Provisioned |
|-------|-------------|
| 3× Debian guests (template + AI VMs) | 512 GB each |
| Kali / Win 11 | 50 GB each |
| Win 7 | 40 GB |
| HAOS (+EFI) | 32 GB (+4 MB) |
| HBCD PE | 32 GB |
| pve-monitor rootfs | 16 GB |
| turnkeyFS rootfs + data | 8 GB + 100 GB |

The big Debian disks are mostly empty (golden template + light service VMs), so
actual pool usage stayed far below capacity. **Gap**: I never set alerts on
`pvesm status` thin-pool usage — that's on the improvement list
([09-lessons-learned.md](09-lessons-learned.md)).

## ISO library (`/var/lib/vz/template/iso`)

| ISO | Size | Used by |
|-----|------|---------|
| Windows 11 24H2 (build 26100.4349, en-US) | ~5.0 GB | VM 103 |
| Kali Linux 2026.2 installer (amd64) | ~4.5 GB | VM 101 |
| Windows 7 x64 | ~3.1 GB | VM 102 |
| HBCD PE x64 (WinPE rescue) | ~3.1 GB | VM 100 |
| Home Assistant OS ova 18.5 (qcow2) | ~0.9 GB | VM 107 |

## Container templates (`/var/lib/vz/template/cache`)

- `debian-13-standard_13.6-1_amd64.tar.zst` — base for CT 108 (pve-monitor)
- `debian-13-turnkey-fileserver_19.0-2_amd64.tar.gz` — appliance for CT 109 (turnkeyFS)

## Backups

`vzdump.cron` was exported empty — **no scheduled backup jobs existed**. This is
the lab's biggest known gap; the backup plan (vzdump → offsite, plus tested
restores) is described in [09-lessons-learned.md](09-lessons-learned.md).