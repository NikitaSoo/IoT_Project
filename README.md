
# IoT PKI and Secure Device Onboarding

## Project Overview

Zero-touch sensor fleet: ESP32 sensors obtain certificates
automatically from our own Certificate Authority (step-ca),
send data over mutual TLS to an MQTT broker (Mosquitto),
and display sensor data on a Grafana dashboard.

The project aims to demonstrate secure device onboarding,
individual device identities, encrypted communication,
and selective certificate revocation.

The final system should prevent unauthorized devices
from accessing the MQTT infrastructure and allow compromised
devices to be disconnected through certificate revocation.

## Team

- Nikita
- Danil
- Ali

## Project Objectives

- Establish a private Public Key Infrastructure (PKI).
- Provide unique cryptographic identities for IoT devices.
- Implement secure token-based device onboarding.
- Establish encrypted MQTT communication using mutual TLS.
- Collect and visualize sensor measurements.
- Prevent unauthorized device access.
- Demonstrate selective certificate revocation.
- Provide reproducible deployment and technical documentation.

## System Architecture

The following diagram represents the planned final system.

```mermaid
flowchart TD
    A[Root CA] --> B[Intermediate CA]
    B --> C[Device Certificate Enrollment]
    C --> D[ESP32 + BME280]
    D -->|MQTT over mTLS| E[Mosquitto MQTT Broker]
    E --> F[Data Storage]
    F --> G[Grafana Dashboard]
    B -. Certificate Revocation .-> H[Revocation Enforcement]
    H -. Planned Integration .-> E
```

The Certificate Authority provides trusted device
identities.

ESP32 devices will use individual certificates and
private keys to authenticate with the MQTT broker.

Sensor measurements will be collected, stored and
visualized through Grafana.

The MQTT broker will be configured to reject unauthorized
devices and enforce the project's revocation policy.

## Technology Stack

| Component | Technology |
|---|---|
| IoT Hardware | ESP32 |
| Environmental Sensor | BME280 |
| Certificate Authority | Smallstep CA 0.30.2 |
| Certificate Management | Smallstep CLI 0.30.2 |
| Certificates | X.509 |
| Device Key Algorithm | ECDSA P-256 |
| Communication Protocol | MQTT |
| Transport Security | TLS / mTLS |
| MQTT Broker | Eclipse Mosquitto |
| Dashboard | Grafana |
| Database | To be finalized |
| Containerization | Docker |
| Deployment | Docker Compose |
| Version Control | Git and GitHub |
| Project Management | GitHub Projects |

## Repository Structure

```text
IoT_Project/
├── ca/
│   ├── docker-compose.yml
│   ├── README.md
│   ├── SECURITY_TESTS.md
│   └── CERTIFICATE_MANAGEMENT.md
├── broker/
├── dashboard/
├── docs-and-file/
├── .gitignore
└── README.md
```

- `ca/` - Certificate Authority and PKI documentation.
- `broker/` - MQTT broker configuration.
- `dashboard/` - Grafana and database integration.
- `docs-and-file/` - Additional project files and documentation.

The docs-and-file directory is part of the planned
repository structure.

## Project Implementation Phases

| Phase | Description | Status |
|---|---|---|
| Phase 1 | PKI and Certificate Management | Finalization |
| Phase 2 | MQTT Broker and mTLS | Planned |
| Phase 3 | ESP32 Secure Onboarding | Pending Hardware |
| Phase 4 | Sensor Data Transmission | Planned |
| Phase 5 | Database and Grafana Dashboard | Planned |
| Phase 6 | End-to-End Security Testing | Planned |

## Phase 1 - PKI and Certificate Management

The main technical implementation of Phase 1 has been
completed and tested in a local laboratory environment.

No physical IoT components were required.

### Completed Implementation

- Private Smallstep Certificate Authority.
- Root CA and Intermediate CA.
- Persistent CA storage using Docker volumes.
- Localhost-only published CA endpoint.
- Individual simulated device certificates.
- Unique device private keys.
- Certificate chain validation.
- One-time onboarding tokens.
- Certificate renewal.
- Passive certificate revocation.
- Sensitive file protection.
- Git ignore rules for PKI credentials.
- Docker Compose configuration.
- Isolated deployment and persistence testing.

### Simulated Device Identities

Three simulated ESP32 device identities were created
during Phase 1:

- esp32-001
- esp32-002
- esp32-003

Each device received its own certificate and private key.

The esp32-003 certificates were used for revocation
testing. The associated private key was removed
after testing.

The esp32-001 and esp32-002 identities were retained
for subsequent integration testing.

Device certificates may expire before the next
integration phase and may require renewal or re-enrollment.

### Security Testing

| Security Test | Result |
|---|---|
| Unique device public keys | PASS |
| Certificate and private key matching | PASS |
| Certificate chain validation | PASS |
| Untrusted certificate rejection | PASS |
| One-time token enrollment | PASS |
| Token replay protection | PASS |
| Expired token rejection | PASS |
| Server-side identity validation | PASS |
| Certificate renewal | PASS |
| Passive certificate revocation | PASS |
| Unaffected device renewal | PASS |
| Temporary credential cleanup | PASS |
| Isolated Docker Compose deployment | PASS |
| Root CA persistence | PASS |
| Hardened file permission persistence | PASS |

All listed tests passed within their defined local
laboratory testing scope.

### Deployment Security Finding

During isolated Docker Compose deployment testing,
the automatically generated CA password file had
permissions 644.

The permissions were corrected to 600.

The corrected permissions remained unchanged after
container recreation.

This hardening step is included in the PKI deployment
documentation.

### Remaining Phase 1 Work

- Final documentation review.
- Final deployment configuration verification.
- Git history security review.
- Legacy CA environment review.
- Pull request and team review.

## Getting Started

### Prerequisites

- Git
- Docker Engine or Docker Desktop
- Docker Compose
- Terminal environment

Windows developers may use Docker Desktop with WSL 2.

### PKI Deployment

Review the PKI deployment documentation before starting
the Certificate Authority.

The CA deployment instructions are available in:

[PKI Overview and Deployment](ca/README.md)

Validate the Docker Compose configuration from the
repository root:

```bash
docker compose -f ca/docker-compose.yml config --quiet
```

For a fresh environment, follow the deployment and
security hardening instructions in the PKI documentation.

Do not start a new CA over an existing manually deployed
CA without planning the migration.

### CA Health Check

After successful deployment:

```bash
docker exec step-ca step ca health
```

Expected result:

```text
ok
```

## PKI Documentation

| Document | Description |
|---|---|
| [PKI Overview](ca/README.md) | Architecture, deployment and security measures |
| [Security Tests](ca/SECURITY_TESTS.md) | Test procedures, results and limitations |
| [Certificate Management](ca/CERTIFICATE_MANAGEMENT.md) | Certificate lifecycle and management commands |

## Security Guidelines

Never commit sensitive runtime data to the repository.

This includes:

- CA private keys.
- Device private keys.
- Provisioner passwords.
- Onboarding tokens.
- Password files.
- CA databases.
- Sensitive initialization logs.
- Unreviewed runtime configuration files.

Each developer should initialize an independent local
CA environment unless a shared development CA has been
explicitly configured by the team.

Independent CA environments have different trust anchors.
Certificates issued by one CA are not automatically
trusted by another CA.

Review all staged changes before committing or pushing.

Git ignore rules reduce accidental exposure but are
not a security boundary.

## Current Limitations

The current implementation is a laboratory prototype
and is not production-ready.

The following features have not yet been implemented
or fully verified:

- Physical ESP32 device onboarding.
- Device-side private key generation and protection.
- MQTT mutual TLS authentication.
- MQTT rejection of unauthorized devices.
- Active certificate revocation enforcement.
- Automatic device certificate renewal.
- Sensor data collection.
- Database integration.
- Grafana visualization.
- Full CA database backup and recovery.
- End-to-end security validation.

Passive certificate revocation prevents certificate
renewal but does not immediately invalidate an existing
certificate for every TLS client.

The Root CA private key is currently stored within
the CA container's persistent volume.

Stronger root key isolation would be required for
a production deployment.

## Development Workflow

- Use GitHub Projects to manage project tasks.
- Create feature branches for development work.
- Review changes before merging.
- Use pull requests for team review.
- Keep technical documentation up to date.
- Record completed work and actual working hours.
- Never share sensitive credentials through GitHub,
  email or team communication channels.

## References

- [Smallstep Documentation](https://smallstep.com/docs/)
- [Docker Documentation](https://docs.docker.com/)
- [Eclipse Mosquitto](https://mosquitto.org/)
- [Grafana Documentation](https://grafana.com/docs/)
- [ESP-IDF Documentation](https://docs.espressif.com/)
