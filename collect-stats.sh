#!/usr/bin/env bash
# collect-stats.sh — run ON the Proxmox host to gather the real lab numbers.
# Usage:  bash collect-stats.sh > lab-stats.md   then paste into README.md
set -uo pipefail
echo "# Lab stats — $(date -Is) on $(hostname)"
echo; echo '## pveversion';        pveversion 2>/dev/null || echo "(not a PVE host?)"
echo; echo '## qm list (VMs)';     qm list 2>/dev/null
echo; echo '## pct list (CTs)';    pct list 2>/dev/null
echo; echo '## counts';            echo "VMs: $(qm list 2>/dev/null | tail -n +2 | wc -l | tr -d ' ')  CTs: $(pct list 2>/dev/null | tail -n +2 | wc -l | tr -d ' ')"
echo; echo '## tailscale status';  tailscale status 2>/dev/null || echo "(tailscale not on this host)"
echo; echo '## tailnet peers';     tailscale status 2>/dev/null | tail -n +2 | wc -l | tr -d ' '
echo; echo '## interfaces';        ip -br a 2>/dev/null
echo; echo '## memory / disk';     free -h 2>/dev/null; df -h / 2>/dev/null
echo; echo '## uptime';            uptime
