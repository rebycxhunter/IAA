# IAA Cybersecurity & Data Engineering Lab

A beginner-friendly cybersecurity and data-engineering lab built around a fictional government organization (IAA) and a fictional hacktivist collective (GhostWire). The user plays the role of an IAA SOC defender investigating simulated adversary activity.

## Architecture

Two Proxmox VMs, both running Debian 13:

- **`IAA-LAB01`** — Docker-based IAA endpoint simulations, GhostWire adversary environment, and benign employee activity generators. Produces telemetry.
- **`IAA-ELK01`** — separate Docker-managed ELK stack (Elasticsearch, Logstash, Kibana) that receives, processes, stores, and presents telemetry.

## Status

Architecture planning / brainstorming. Implementation has not started — no code or configuration has been written yet. See `IAA_Project_Handover.md` for the full handover document, confirmed decisions, and open questions.
