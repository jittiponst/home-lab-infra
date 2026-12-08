# 05 — Virtual machines

Raw configs: [`configs/guests/qemu/`](../configs/guests/qemu/) · inventory table in the [root README](../README.md#inventory)

## Common configuration choices

- **CPU type `x86-64-v2-AES`** for every guest — a modern baseline that Windows 11
  and current Linux distros are happy with, while staying migratable
- **`virtio-scsi-single`** controller for most VMs (one LUN per disk = best
  performance with IOthreads); virtio NICs on the Linux guests, rtl8139 where
  an old OS/PE needs generic driver support
- **QEMU guest agent enabled** (`agent: 1`) on the Linux guests and Windows testbeds
  for clean shutdown, IP reporting, and filesystem freeze
- All NICs on bridge `vmbr0` with the per-NIC `firewall=1` flag
- Creation timestamps live in each config's `meta:` line (Oct–Nov 2026)

## Per-guest notes

### 100 — hbcd-pe (rescue)
Hiren's BootCD PE x64 on a 32 GB SATA disk, booted from the PE ISO first
(`boot: order=sata0;ide2;net0`). rtl8139 NIC for maximum PE compatibility.
Purpose: a bootable Windows recovery environment on demand — partition tools,
password/reset utilities, image mounting — without touching the host.

### 101 — kali (security lab)
Kali Linux 2026.2 installed from the official installer ISO, 50 GB disk, 6 GB RAM.
The attack side of the security practice environment; reachable only via the
tailnet (see [08-security.md](08-security.md)).

### 102 — windows7 (legacy testbed)
Windows 7 x64 on the **i440fx** machine type (period-correct chipset), 40 GB disk.
SPICE enhancements enabled (`foldersharing=1,videostreaming=all`) and
`vga: clipboard=vnc` so clipboard/file sharing works with the old guest tools.
Use case: legacy software and old-OS behavior testing.

### 103 — windows11 (modern testbed)
Windows 11 24H2 (build 26100.4349) with the full modern stack PVE requires:
**OVMF/UEFI** (`bios: ovmf`, 4 MB `efidisk0` with pre-enrolled keys),
**vTPM 2.0** (`tpmstate0`), and the **q35** machine type. 50 GB SATA disk, 8 GB RAM —
the hungriest guest, so it runs on demand.

### 104 — debian-vm-13 (golden template)
`template: 1`. Debian 13 with the guest agent baked in, 512 GB thin disk
(`base-104-disk-0`). Full-cloned into 105 and 106 instead of reinstalling —
the pattern that kept Linux guest setup consistent and fast.

### 105 — ai-backbone
Debian 13 clone running **omniroute** and **hindsight**, my AI backbone services
(see [07-workloads.md](07-workloads.md)). 512 GB thin disk, 4 GB RAM.

### 106 — hermes-agent
Debian 13 clone dedicated to the **Hermes agent environment** — kept separate
from 105 so agent experiments (packages, sandboxes, breakage) never touch the
backbone VM. 512 GB thin disk, 3.5 GB RAM.

### 107 — haos (smart home)
Home Assistant OS imported from the `haos_ova-18.5` image, running under OVMF/q35
with a **serial console** (`vga: serial0`, `serial0: socket`) — the supported
HAOS console path. 32 GB SCSI disk + 4 MB EFI disk, only 2 cores / 3 GB RAM:
a good example of right-sizing a lightweight appliance guest.