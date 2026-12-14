# Endpoints

Per-endpoint configuration for the simulated IAA devices. The containers themselves are defined in `../docker-compose.yml` (one container per device, static IPs on `192.168.50.0/24`).

Planned contents per endpoint: Dockerfile (when a stock `debian:13` image is no longer enough), services, simulated users, and telemetry shippers. Endpoint user identities and activity profiles are still open decisions — see `IAA_Project_Handover.md` section 11.
