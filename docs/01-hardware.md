# 01 — Hardware

## The machine

| | |
|---|---|
| Model | Dell Alienware 15 R3 — a 2017 gaming laptop repurposed as a server |
| CPU | Intel Core i7 HQ-series, 4 cores / 8 threads (supports x86-64-v2 + AES-NI) |
| RAM | 16 GB DDR4 |
| Storage | 512 GB NVMe (single disk) |
| Network | 1× GbE onboard (`enp6s0`); Wi-Fi present but unused in the server role |

## Why a laptop?

- **Built-in "UPS"**: the battery rides through power cuts — no external UPS needed
- **Compact and quiet** enough to live on a desk
- Plenty of CPU for a 4C/8T homelab: the x86-64-v2-AES CPU type used for all
  guests is fully supported

Trade-offs accepted:

- No IPMI/baseboard management console — recovery means attaching a display
- 16 GB RAM is the hard ceiling (see the overcommit note below)
- Single NVMe, no redundancy — backups are the only protection (see
  [09-lessons-learned.md](09-lessons-learned.md))
- Gaming-laptop thermals under 24/7 load — fans/thermal paste maintained,
  power limits kept sane

## Disk layout

One 512 GB NVMe, fully committed to LVM (hybrid MBR boot: bios_grub + EFI):

```
/dev/nvme0n1
├── p1   1 MB    bios_grub
├── p2   1 GB    EFI system partition (vfat, mounted at /boot/efi)
└── p3   ~511 GB LVM physical volume → VG "pve"
    ├── root    96 GB   ext4  →  /
    ├── swap     8 GB   swap
    └── data   ~400 GB  LVM thin pool  →  storage "local-lvm"
```

The thin pool holds every guest disk (VM and container), so provisioned sizes
can exceed physical capacity safely as long as actual usage stays low —
see [03-storage.md](03-storage.md).

## RAM budget

| Consumers | GB |
|-----------|----|
| Guest RAM if *everything* ran at once | ~41 |
| Physical RAM | 16 |

The lab is deliberately overcommitted: heavy guests (Windows 11 at 8 GB, the AI
VMs) are started selectively rather than all at once. Proxmox's memory
ballooning and KSM help absorb the difference.