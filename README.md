# IAA Cybersecurity & Data Engineering Lab

A beginner-friendly cybersecurity and data-engineering lab built around a fictional government organization (IAA) and a fictional hacktivist collective (GhostWire). You play the IAA SOC defender investigating simulated adversary activity.

## Architecture

Two Proxmox VMs on a virtual bridge, both Debian 13, each with its own Docker Compose project:

- **`IAA-LAB01`** — runs `lab/`: simulated IAA endpoints, the GhostWire adversary container, and benign activity generators. Produces telemetry.
- **`IAA-ELK01`** — runs `elk/`: Elasticsearch, Logstash, Kibana. Receives telemetry on port 5044, stores and presents it.

See `docs/network-design.md` for addressing and the LAB01 → ELK01 telemetry path, and `IAA_Project_Handover.md` for all confirmed decisions and open questions.

## Quick start

On **IAA-LAB01**:

```bash
git clone <repo-url> IAA && cd IAA
docker compose -f lab/docker-compose.yml up -d
```

On **IAA-ELK01**:

```bash
git clone <repo-url> IAA && cd IAA
docker compose -f elk/docker-compose.yml up -d
```

Then open Kibana at `http://<IAA-ELK01-IP>:5601`.

Validate the Compose files on either VM with `tests/validate-compose.sh`.

## Status

Foundation scaffolded; endpoint services, GhostWire scenarios, activity generators, and Logstash parsing are still to be built — one decision at a time per the handover doc.
