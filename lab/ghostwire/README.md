# GhostWire

Adversary simulation environment, running as container `GW-ATTACK01` (192.168.50.30).

Planned components (not yet implemented):

- Terminal scenario manager — CLI for selecting and launching exercises.
- Remote activity engine — drives activity from GW-ATTACK01 toward IAA endpoint containers over the lab network (SSH for Linux targets).
- Private scenario tracker — ground truth (scenario ID, intended sequence, targets, expected vs actual outcome). Must never appear in analyst-facing telemetry.
- Dedicated GhostWire lab accounts on each target, separate from employee credentials.
