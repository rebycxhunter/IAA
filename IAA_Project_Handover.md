# IAA Cybersecurity & Data Engineering Lab
## Project Handover

**Status:** Foundation scaffolded; endpoint/GhostWire/ELK internals still to build  
**Implementation:** Started — repo scaffolding committed (see section 13). Build one decision at a time.  
**Last updated:** 14 December 2026

---

## 1. Project purpose

IAA is a fictional, small, secretive government organization with a classified atmospheric-control program. The lab uses this fictional setting to create a practical cybersecurity and data-engineering environment.

The user takes the role of an IAA Security Operations Center (SOC) defender. A fictional hacktivist collective, **GhostWire**, generates adversary activity for investigation.

The lab's goals include:

- Security monitoring, threat hunting, and incident investigation.
- Controlled attack simulation, including failed and successful activity.
- Endpoint and application telemetry generation.
- Log collection, parsing, transformation, normalization, and enrichment.
- Elasticsearch, Logstash, and Kibana (ELK).
- Event correlation, dashboards, and alerting.
- GitHub-based version control.
- AI-assisted development from VS Code.

Keep the project beginner-friendly and manageable. Make architectural decisions incrementally rather than overengineering.

## 2. Current high-level architecture

**Decision: Use two Proxmox LXC containers (unprivileged), both running Debian 13.**

Keep the IAA simulation environment separate from the ELK stack. Each container has its own Docker environment and its own Docker Compose project.

**LXC note:** Both containers must be created as *unprivileged* LXC containers so that Docker can run safely inside them.

```text
                         VS Code
                  AI coding agent + GitHub
                            |
                 Project repository
                    /           \
                   /             \
       Proxmox LXC 1            Proxmox LXC 2
       IAA-LAB01                IAA-ELK01
       Debian 13                Debian 13
       Docker                   Docker
       IAA simulation           ELK stack
       GhostWire                Elasticsearch
       Simulated endpoints      Logstash
       Benign activity          Kibana
                   \             /
                    \           /
                 Internal lab network
                 Telemetry forwarding
```

### LXC container 1 — `IAA-LAB01`

- OS: Debian 13.
- Runs Docker Engine and Docker Compose.
- Hosts the IAA endpoint simulations.
- Hosts GhostWire's scenario manager and remote activity engine.
- Runs benign employee activity generators.
- Produces endpoint and application telemetry.
- Sends telemetry to the separate ELK container.

### LXC container 2 — `IAA-ELK01`

- OS: Debian 13.
- Runs Docker Engine and Docker Compose independently of IAA-LAB01.
- Hosts Elasticsearch, Logstash, and Kibana.
- Receives, processes, stores, and presents IAA telemetry.
- Can be maintained, upgraded, or restarted separately from the IAA simulation environment.

**Important:** The ELK stack is not to be hosted inside the IAA lab container. It has its own Proxmox LXC container and Docker Compose environment.

## 3. IAA organization and endpoints

IAA is a fictional organization with:

- One headquarters.
- Eleven employees.
- Five logical employee workstations.
- No Active Directory.

Proposed employee distribution:

| Department | Employees |
|---|---:|
| Executive Office | 1 |
| Intelligence Division | 2 |
| Research Division | 2 |
| Field Operations | 2 |
| IT Department | 1 |
| Security Operations | 2 |
| Administration | 1 |
| **Total** | **11** |

Proposed logical workstation identities:

| Logical endpoint | Department |
|---|---|
| `IAA-WIN-EXEC-01` | Executive Office |
| `IAA-LIN-INTEL-01` | Intelligence |
| `IAA-LIN-RESEARCH-01` | Research |
| `IAA-LIN-FIELD-01` | Field Operations |
| `IAA-LIN-ITSEC-01` | IT / Security |

Employees have individual identities even if they share a logical workstation. The final mapping of employees to simulated containers is still open.

## 4. Docker-based endpoint simulation

The earlier seven-VM design was simplified. The IAA endpoints will be represented by Docker containers on `IAA-LAB01`, rather than separate Proxmox VMs.

**Decision: One container per simulated endpoint/device.**

Each endpoint container should have its own:

- Hostname and logical identity.
- Container-network IP address.
- Services and applications appropriate to its role.
- Simulated users and activity.
- Logs and telemetry.

**Naming convention (confirmed):** `IAA-<OS>-<ROLE>-<NN>` for IAA devices — OS token `WIN`/`LIN`/`MAC`, role token from the org chart (`EXEC`, `INTEL`, `RESEARCH`, `FIELD`, `ITSEC`, `ADMIN`). GhostWire devices use `GW-LIN-<ROLE>`. Examples: `IAA-WIN-EXEC-01`, `GW-LIN-ATTACK01`.

Container identities and IPs:

| Container | IP | Purpose |
|---|---|---|
| `IAA-WIN-EXEC-01` | `192.168.50.10` | Windows-style workstation, Executive Office |
| `IAA-LIN-RESEARCH-01` | `192.168.50.11` | Linux workstation, Research Division |
| `IAA-LIN-FIELD-01` | `192.168.50.12` | Linux workstation, Field Operations |
| `IAA-LIN-ITSEC-01` | `192.168.50.13` | Linux workstation, IT / Security (SOC) |
| `GW-LIN-ATTACK01` | `192.168.50.30` | GhostWire environment |

These addresses are proposals, not deployed or finalized settings. The earlier proposed `192.168.50.0/24` range must be checked against the Docker and Proxmox network design before implementation.

**Windows limitation:** A Linux container producing Windows-style events is a telemetry simulation, not a genuine Windows operating system. It will not reproduce authentic Windows event logging or Windows remote-management behavior. Decide later whether the realism required justifies adding a real Windows VM.

The five logical employee workstations do not necessarily need to map one-to-one to containers. The final endpoint model remains to be designed.

## 5. GhostWire adversary environment

GhostWire is a fictional hacktivist collective. Its simulation environment will run as a dedicated container, `GW-ATTACK01`, on `IAA-LAB01`.

Proposed components:

### Terminal scenario manager
A command-line interface for selecting and launching exercises.

### Remote activity engine
Coordinates activity from GhostWire toward IAA endpoint containers over the lab network. The intended model is remote activity against targets, rather than generating all attack evidence locally on the target.

SSH is a natural remote-access mechanism for Linux targets. Windows-style remote activity requires a separate decision because a Linux-based Windows telemetry simulation is not a real Windows host.

### Private scenario tracker
Keeps exercise ground truth, such as:

- Scenario identifier.
- Intended activity and sequence.
- Target endpoints.
- Expected results.
- Actual execution outcome.

Scenario identifiers and answers must not appear in analyst-facing telemetry or dashboards. The SOC analyst should investigate the evidence and determine what happened. An instructor/ground-truth view may be considered later.

### GhostWire lab accounts
**Decision: Use dedicated lab accounts, separate from employee credentials.**

Use separate GhostWire accounts on individual target endpoints, with controlled permissions. Do not use real employee credentials for exercises. Account names and permissions are not finalized.

## 6. Simulation model and scenario ideas

**Decision: Combined simulation model.**

- Benign employee activity runs continuously.
- The user manually launches attack scenarios.
- Both failed and successful simulated activity are supported.
- Scenario difficulty should be adjustable later.
- Initial exercises should be beginner-friendly and reasonably easy to investigate.
- Scenario labels remain private to the simulation engine.

Proposed scenario concepts (not implemented or fully specified):

| Scenario name | General theme |
|---|---|
| Operation Ghost Signal | Reconnaissance and authentication attempts |
| Operation Insider | Suspicious employee-account behavior |
| Operation Classified | Unauthorized research-document access and simulated exfiltration |
| Operation Blackout | Simulated service disruption |

All attack activity must remain within the authorized lab environment.

## 7. ELK and data engineering

ELK runs on the separate `IAA-ELK01` LXC container, using Docker Compose independently of the IAA lab.

Core components:

- Elasticsearch — storage and indexing.
- Logstash — parsing, transformation, normalization, and enrichment.
- Kibana — searches, dashboards, visualizations, alerts, and investigation.

Potential telemetry sources:

- Linux authentication and system logs.
- Windows-style event telemetry.
- Application and web-server logs.
- Network activity.
- JSON, CSV, and plain-text data.

Collection technology (for example, Elastic Agent or Beats) has not been finalized.

Learning objectives:

- Log collection and ingestion.
- Parsing and transformation.
- Schema normalization, potentially using ECS.
- Enrichment and event correlation.
- Elasticsearch indices, mappings, and templates.
- Data quality, duplicate events, and malformed records.
- Retention and pipeline monitoring.
- Dashboards, alerts, threat hunting, and incident investigation.

## 8. VS Code, AI agent, and GitHub

**Decisions:**

- VS Code is the central development workspace.
- The user wants an AI coding agent to help write, explain, review, and troubleshoot project code.
- GitHub will provide version control and project history.
- The repository should contain the configuration and documentation needed to maintain and recreate the lab.

The AI agent should help with Docker Compose files, endpoint simulations, activity generators, GhostWire scenario components, Logstash pipelines, Elasticsearch mappings, Kibana dashboards, tests, and documentation.

The user should be able to review changes and approve commands. Do not assume the agent should operate autonomously without review.

Proposed repository structure (not final):

```text
IAA/
├── lab/
│   ├── docker-compose.yml
│   ├── endpoints/
│   ├── ghostwire/
│   └── activity-generators/
├── elk/
│   ├── docker-compose.yml
│   ├── elasticsearch/
│   ├── logstash/
│   └── kibana/
├── docs/
├── tests/
└── README.md
```

The `lab/` and `elk/` directories should have separate Compose projects so each environment can be managed independently.

## 9. Network design

Earlier, the user chose a simple network approach:

- Keep networking simple.
- Use static IPs for predictable endpoint identities and easier troubleshooting.
- Avoid a dedicated firewall/router VM for now.
- Keep the lab isolated from the home network and public internet by default.

The earlier one-network proposal was made when all services were expected to be on one environment. With ELK now on a separate LXC container, the cross-environment network design must be revisited before implementation.

Important distinction: Docker container IPs inside one LXC container are not automatically routable from containers in another. Telemetry forwarding between `IAA-LAB01` and `IAA-ELK01` must use a deliberate, reachable network path. Do not assume the proposed endpoint container IPs are the addresses that the other environment will connect to.

## 10. Decisions confirmed so far

| Area | Current decision |
|---|---|
| Organization | Fictional IAA |
| Adversary | GhostWire |
| Employees | 11 |
| Headquarters | One |
| Defender perspective | IAA SOC |
| Active Directory | Not included |
| Hypervisor | Proxmox |
| LXC container count | Two |
| Container operating system | Debian 13 on both |
| Container type | Unprivileged (required for Docker inside) |
| IAA environment | Dedicated `IAA-LAB01` LXC container |
| ELK environment | Separate `IAA-ELK01` LXC container |
| Container management | Docker / Docker Compose |
| Endpoint model | One container per simulated device |
| Naming convention | `IAA-<OS>-<ROLE>-<NN>` for IAA devices; `GW-LIN-*` for GhostWire |
| GhostWire control | Terminal-based scenario manager |
| Attack model | Remote activity from GhostWire |
| Employee activity | Continuous benign activity |
| Attack activation | Manually launched scenarios |
| GhostWire credentials | Dedicated lab accounts, separate per target |
| Scenario ground truth | Private, not exposed to SOC analyst |
| Development | VS Code |
| AI assistance | VS Code-integrated coding agent desired |
| Version control | GitHub (`github.com/rebycxhunter/IAA`, SSH remote, branch `main`) |
| IP assignment | Endpoint containers static on `192.168.50.0/24` (LAB01-internal); LXC containers on vmbr: LAB01 `192.168.1.224`, ELK01 `192.168.1.223` |
| Cross-environment connectivity | Proxmox virtual bridge (vmbr); LXC containers routable at host level |
| Telemetry forwarding | Filebeat container on LAB01 → ELK01 container IP `192.168.1.223:5044` (Logstash beats input); endpoints write NDJSON to shared `iaa_logs` volume |
| ELK version | 8.17.0 pinned, single-node, security disabled (lab-only) |
| Git workflow | Plain commits, no AI co-author trailer |

## 11. Open decisions and next steps

These are not settled yet:

1. LXC container CPU, RAM, and disk allocations.
2. Debian 13 container template details and Docker installation approach.
3. Final Proxmox network and cross-container connectivity.
4. Final IP plan, including host and container addresses.
5. Final Docker container breakdown and mapping to five logical workstations.
6. Whether a real Windows VM is eventually needed.
7. Windows telemetry simulation method.
8. Endpoint user identities, services, and activity profiles.
9. GhostWire account names and permissions.
10. Scenario definitions and execution behavior.
11. Telemetry collection and forwarding method.
12. ELK versions, configuration, storage, and retention.
13. VS Code AI coding agent selection and workflow.
14. GitHub repository setup and branching/commit practices.
15. Backup, testing, and recovery strategy.

## 12. Working rules for the next conversation

- Implementation has begun (user explicitly requested it) — the earlier "do not write code" freeze is lifted, but keep building incrementally.
- **Do not push commits with an AI co-author trailer — user preference.**
- Continue one decision at a time.
- Explain technical concepts in beginner-friendly language.
- Keep the design simple and avoid unnecessary VMs or services.
- Preserve confirmed decisions. Only revisit them when a new requirement makes a change necessary.
- Clearly distinguish confirmed decisions from proposals and unresolved questions.

---

### Current project baseline

Two unprivileged Proxmox LXC containers, both running Debian 13:

1. `IAA-LAB01` — Docker-based IAA endpoint simulations, GhostWire, and benign activity.
2. `IAA-ELK01` — a separate Docker-managed ELK stack.

The overall project is developed and version-controlled through VS Code and GitHub, with assistance from an AI coding agent.

---

## 13. Session log — foundation scaffolding (14 December 2026)

What was done in the first implementation session (commits `fb474fb`, `a59a77e`, plus this update, on `main`):

- **Repo set up on GitHub** (`github.com/rebycxhunter/IAA`). SSH key added to the GitHub account; remote switched from HTTPS to `git@github.com:rebycxhunter/IAA.git`. Commits are pushed over SSH.
- **README.md** rewritten with project overview, architecture, and quick start for both VMs.
- **`lab/docker-compose.yml`** — Compose project `iaa-lab`, bridge network `192.168.50.0/24` (gateway `.1`), five `debian:13` containers held alive with `sleep infinity`:
  - `IAA-WIN-SIM01` (192.168.50.10), `IAA-LINUX01` (.11), `IAA-LINUX02` (.12), `IAA-LINUX03` (.13), `GW-ATTACK01` (192.168.50.30)
- **`elk/docker-compose.yml`** — independent Compose project `iaa-elk` with Elasticsearch, Logstash, Kibana **8.17.0**, single-node, `xpack.security.enabled=false`, ES heap 512m, named volume `es_data`. Logstash publishes beats input on host port **5044**; Kibana on **5601**; ES on **9200**.
- **`elk/logstash/pipeline/iaa-telemetry.conf`** — beats input :5044 → Elasticsearch output, index `iaa-logs-%{+YYYY.MM.dd}`. Filter section is an empty TODO.
- **`docs/network-design.md`** — records the Proxmox virtual-bridge decision, placeholder host IPs (LAB01 `192.168.100.10`, ELK01 `192.168.100.20` — confirm against the real bridge), and the telemetry path: endpoint container → LAB01 host IP → vmbr → ELK01 host IP:5044 → Logstash.
- **`lab/endpoints/`, `lab/ghostwire/`, `lab/activity-generators/`** — placeholder READMEs describing planned contents; no logic implemented yet.
- **`tests/validate-compose.sh`** — runs `docker compose config` on both projects (to be run on the LXC containers; Docker not available in the dev sandbox, YAML syntax verified locally).
- **`.gitignore`** — `.env`, logs, ES data dir.

### Not done yet / next steps

1. User spins up the two Proxmox LXC containers (unprivileged) on the virtual bridge; report actual container IPs to replace the placeholders in `docs/network-design.md`.
2. Install Docker on both LXC containers, clone the repo, run each Compose project, run `tests/validate-compose.sh`.
3. Then, one decision at a time: telemetry shipper on LAB01 (Beats → ELK01 host IP:5044), endpoint services/users, GhostWire scenario manager, activity generators, Logstash parsing/ECS, Kibana dashboards.

---

## 14. Session log — LXC migration and LAB01 bring-up (14 December 2026)

Commits `5755c13`, `90a83f1` on `main`:

- **Top-level environments changed from two Proxmox VMs to two unprivileged Proxmox LXC containers** (Debian 13), because LXC containers are fast to spin up/snapshot. Unprivileged + `nesting=1` required for Docker inside.
- **Both LXC containers are running with internet access.** Confirmed IPs on the vmbr: `IAA-LAB01` = `192.168.1.224`, `IAA-ELK01` = `192.168.1.223`. Recorded in `docs/network-design.md`; telemetry path is endpoint container (192.168.50.x) → LAB01 `192.168.1.224` → ELK01 `192.168.1.223:5044`.
- **Recommended specs** (open decision 1, pending confirmation): LAB01 2 vCPU / 4096 MiB RAM / 20 GB disk; ELK01 2 vCPU / 6144–8192 MiB RAM / 40 GB disk.
- **Docker install:** official download.docker.com apt repo failed on the minimal LXC template (no `gpg`, repo never verified). Using Debian's own `docker.io` + `docker-compose` packages instead.
- **IAA-LAB01 status:** Docker + Compose installed, repo cloned over HTTPS (`https://github.com/rebycxhunter/IAA.git`), `lab/` Compose project up — five containers on `192.168.50.0/24` (WIN-SIM01 .10, LINUX01 .11, LINUX02 .12, LINUX03 .13, GW-ATTACK01 .30).
- **IAA-ELK01 status:** not started yet — git/repo not pulled on ELK01. Next: `apt-get install -y git docker.io docker-compose`, clone repo, `cd elk && docker compose up -d`, verify with `curl http://192.168.1.223:9200`. If ES fails on `vm.max_map_count`, set it on the **Proxmox host** (`sysctl -w vm.max_map_count=262144`) since LXC shares the host kernel.
- **Still open:** port 5044 reachability test LAB01 → ELK01, telemetry shipper choice, all endpoint/GhostWire/Logstash/Kibana build-out.

---

## 15. Session log — ELK up, network proven, Filebeat shipper added (14 December 2026)

- **IAA-ELK01 is fully up:** git + `docker.io`/`docker-compose` installed, repo cloned, `elk/` Compose project running. ES reachable on `192.168.1.223:9200`; Logstash beats input on 5044; Kibana on 5601.
- **Cross-environment path verified from LAB01:** `nc -vz 192.168.1.223 5044` and `9200` both succeed.
- **Telemetry shipper decided (open decision 11):** Filebeat 8.17.0 as a sixth service in `lab/docker-compose.yml` (`lab/filebeat/filebeat.yml`), tailing NDJSON logs from the shared `iaa_logs` volume (mounted into all five endpoint containers at `/var/log/iaa`) and shipping to `192.168.1.223:5044`.
- **Next:** `git pull` on LAB01, `docker compose up -d` in `lab/`, write a test JSON line into `/var/log/iaa/` from an endpoint container, confirm the document appears in the `iaa-logs-*` index (Kibana Discover or `curl 192.168.1.223:9200/iaa-logs-*/_search`).

---

## 16. Session log — benign activity generator on IAA-LINUX01 (14 December 2026)

- Added `lab/activity-generators/benign-linux01.sh`: loops every 3–7 s appending NDJSON events (SSH login, file access, HTTP request, process start) with random fake users to `/var/log/iaa/linux01.log` on the shared `iaa_logs` volume.
- `IAA-LINUX01` in `lab/docker-compose.yml` now runs the generator (`bash /opt/activity/benign-linux01.sh`, script mounted read-only) instead of `sleep infinity`.
- This also re-tests the Filebeat → Logstash → ES pipeline once filebeat is running (see section 15).

---

## 17. Session log — telemetry pipeline live end to end (17 December 2026)

- **Root cause of earlier failures:** two separate issues. (1) beats image needs `command: ["-e"]` or it crash-loops (`unknown command "container"`). (2) `ndjson`/`keys_under_root` on the Filebeat side trips logstash-input-beats bug [#498](https://github.com/logstash-plugins/logstash-input-beats/issues/498) (`no implicit conversion of String into Hash` in BeatsHandler → connection reset). Workaround committed in `16558fc`: Filebeat ships raw NDJSON lines in `message`; Logstash parses with a `json` filter.
- **Gotcha:** config-only changes need an explicit `docker compose restart <svc>` / `--force-recreate` — `up -d` alone does not restart containers whose compose definition didn't change.
- **Result:** `iaa-logs-*` index created on ELK01, document count climbing (~164 and rising), zero beats TypeErrors. Endpoint → Filebeat → `192.168.1.223:5044` → Logstash → Elasticsearch verified end to end.
- **Next:** create Kibana data view `iaa-logs-*` (http://192.168.1.223:5601) and explore in Discover; then continue with GhostWire scenario manager / remaining endpoint generators.

IAA Cybersecurity & Data Engineering Lab
Project Handover
Status: Architecture planning / brainstorming
Implementation: Not started — no code or configuration should be written until explicitly requested
Last updated: 14 December 2026

1. Project purpose
IAA is a fictional, small, secretive government organization with a classified atmospheric-control program. The lab uses this fictional setting to create a practical cybersecurity and data-engineering environment.

The user takes the role of an IAA Security Operations Center (SOC) defender. A fictional hacktivist collective, GhostWire, generates adversary activity for investigation.

The lab's goals include:

Security monitoring, threat hunting, and incident investigation.
Controlled attack simulation, including failed and successful activity.
Endpoint and application telemetry generation.
Log collection, parsing, transformation, normalization, and enrichment.
Elasticsearch, Logstash, and Kibana (ELK).
Event correlation, dashboards, and alerting.
GitHub-based version control.
AI-assisted development from VS Code.
Keep the project beginner-friendly and manageable. Make architectural decisions incrementally rather than overengineering.

2. Current high-level architecture
Decision: Use two Proxmox VMs, both running Debian 13.

Keep the IAA simulation environment separate from the ELK stack. Each VM has its own Docker environment and its own Docker Compose project.

Plain text
￼
￼
                         VS Code
                  AI coding agent + GitHub
                            |
                 Project repository
                    /           \
                   /             \
       Proxmox LXC 1            Proxmox LXC 2
       IAA-LAB01                IAA-ELK01
       Debian 13                Debian 13
       Docker                   Docker
       IAA simulation           ELK stack
       GhostWire                Elasticsearch
       Simulated endpoints      Logstash
       Benign activity          Kibana
                   \             /
                    \           /
                 Internal lab network
                 Telemetry forwarding
VM 1 — IAA-LAB01
OS: Debian 13.
Runs Docker Engine and Docker Compose.
Hosts the IAA endpoint simulations.
Hosts GhostWire's scenario manager and remote activity engine.
Runs benign employee activity generators.
Produces endpoint and application telemetry.
Sends telemetry to the separate ELK VM.
VM 2 — IAA-ELK01
OS: Debian 13.
Runs Docker Engine and Docker Compose independently of IAA-LAB01.
Hosts Elasticsearch, Logstash, and Kibana.
Receives, processes, stores, and presents IAA telemetry.
Can be maintained, upgraded, or restarted separately from the IAA simulation environment.
Important: The ELK stack is not to be hosted inside the IAA lab VM. It has its own Proxmox VM and Docker Compose environment.

3. IAA organization and endpoints
IAA is a fictional organization with:

One headquarters.
Eleven employees.
Five logical employee workstations.
No Active Directory.
Proposed employee distribution:

Department	Employees
Executive Office	1
Intelligence Division	2
Research Division	2
Field Operations	2
IT Department	1
Security Operations	2
Administration	1
Total	11
￼
Proposed logical workstation identities:

Logical endpoint	Department
IAA-EXEC-01	Executive Office
IAA-INTEL-01	Intelligence
IAA-RESEARCH-01	Research
IAA-FIELD-01	Field Operations
IAA-ITSEC-01	IT / Security
￼
Employees have individual identities even if they share a logical workstation. The final mapping of employees to simulated containers is still open.

4. Docker-based endpoint simulation
The earlier seven-VM design was simplified. The IAA endpoints will be represented by Docker containers on IAA-LAB01, rather than separate Proxmox VMs.

