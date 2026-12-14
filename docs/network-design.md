# Network design

## Confirmed

- Two unprivileged Proxmox LXC containers on a **Proxmox virtual bridge** (vmbr), so the container interfaces are routable to each other.
- Lab is isolated from the home network and public internet by default. No dedicated firewall/router container.

## Confirmed addressing (actual IPs on the vmbr)

| Container | IP on vmbr | Role |
|---|---|---|
| `IAA-LAB01` | `192.168.1.224` | Lab LXC container (Docker) |
| `IAA-ELK01` | `192.168.1.223` | ELK LXC container (Docker) |

## Container networks

- `IAA-LAB01` runs its own bridge network `192.168.50.0/24` (see `lab/docker-compose.yml`). These container IPs are **internal to IAA-LAB01 only** — they are not routable from IAA-ELK01.
- `IAA-ELK01` runs its own default Compose network for Elasticsearch/Logstash/Kibana (see `elk/docker-compose.yml`).

## Telemetry path (LAB01 → ELK01)

```
endpoint container (192.168.50.x)
  → docker NAT → IAA-LAB01 container IP (192.168.1.224)
  → Proxmox vmbr → IAA-ELK01 container IP (192.168.1.223)
  → published port 5044 → Logstash beats input
```

Shippers on LAB01 must therefore target the **ELK01 container IP** `192.168.1.223`, port 5044 — never the endpoint container IPs or the ELK-internal container IPs.
