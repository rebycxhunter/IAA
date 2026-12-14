# Network design

## Confirmed

- Two Proxmox VMs on a **Proxmox virtual bridge** (vmbr), so the VM host interfaces are routable to each other.
- Lab is isolated from the home network and public internet by default. No dedicated firewall/router VM.

## Proposed addressing (confirm against your actual Proxmox bridge when the VMs exist)

| Host | Proposed IP on vmbr | Role |
|---|---|---|
| `IAA-LAB01` | `192.168.100.10` | Lab VM (Docker) |
| `IAA-ELK01` | `192.168.100.20` | ELK VM (Docker) |

These are placeholders — replace with whatever your Proxmox bridge assigns.

## Container networks

- `IAA-LAB01` runs its own bridge network `192.168.50.0/24` (see `lab/docker-compose.yml`). These container IPs are **internal to IAA-LAB01 only** — they are not routable from IAA-ELK01.
- `IAA-ELK01` runs its own default Compose network for Elasticsearch/Logstash/Kibana (see `elk/docker-compose.yml`).

## Telemetry path (LAB01 → ELK01)

```
endpoint container (192.168.50.x)
  → docker NAT → IAA-LAB01 host IP (192.168.100.10)
  → Proxmox vmbr → IAA-ELK01 host IP (192.168.100.20)
  → published port 5044 → Logstash beats input
```

Shippers on LAB01 must therefore target the **ELK01 host IP**, port 5044 — never the container IPs on the ELK VM. Final IP plan remains an open decision (handover section 11, item 4).
