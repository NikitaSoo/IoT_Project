
# PKI and Certificate Authority

## 1. Overview

This directory contains the Public Key Infrastructure (PKI)
implementation for the IoT PKI and Secure Device Onboarding project.

The purpose of the PKI is to provide individual cryptographic
identities for IoT devices and establish a trusted foundation
for secure communication using mutual TLS (mTLS).

Smallstep CA is used as the private Certificate Authority.

## 2. Objectives

- Establish a private Certificate Authority.
- Issue individual certificates for IoT devices.
- Generate unique private keys for each device.
- Support one-time onboarding tokens.
- Prevent unauthorized certificate enrollment.
- Support certificate renewal and passive revocation.
- Prepare certificate-based authentication for MQTT.
- Provide reproducible deployment instructions.

## 3. Technology Stack

| Component | Technology |
|---|---|
| Certificate Authority | Smallstep CA 0.30.2 |
| Certificate Management | Smallstep CLI 0.30.2 |
| Containerization | Docker |
| Deployment | Docker Compose |
| Certificate Format | X.509 |
| Device Key Algorithm | ECDSA P-256 |
| Transport Security | TLS / mTLS |
| Persistent Storage | Docker named volume |
| Target Devices | ESP32 |

## 4. PKI Architecture

```mermaid
flowchart TD
    A[Root CA] --> B[Intermediate CA]
    B --> C[ESP32-001 Certificate]
    B --> D[ESP32-002 Certificate]
    B --> E[ESP32-003 Certificate]

    C -. Planned mTLS .-> F[MQTT Broker]
    D -. Planned mTLS .-> F
    E -. Planned mTLS .-> F
```

The Root CA establishes the trust anchor.

The Intermediate CA issues device certificates.

Each device receives its own certificate and private key.
The planned MQTT broker integration will use certificate-based
authentication to identify trusted devices.

The current implementation uses simulated ESP32 device
identities rather than physical hardware.

## 5. Prerequisites

- Docker Engine or Docker Desktop
- Docker Compose
- Git
- A terminal environment

Windows developers may use Docker Desktop with WSL 2.

## 6. Deployment

### 6.1 Validate the configuration

From the repository root:

```bash
docker compose -f ca/docker-compose.yml config --quiet
```

### 6.2 Start the Certificate Authority

For a fresh environment without an existing container
named step-ca:

```bash
docker compose -f ca/docker-compose.yml up -d
```

The CA is configured to use:

- Container name: step-ca
- Image: smallstep/step-ca:0.30.2
- Local endpoint: https://localhost:9000
- Persistent volume: step-secure

Do not run this command over an existing manually deployed
CA without first planning the migration.

### 6.3 Secure the password file

During isolated deployment testing, the automatic CA
initialization created the password file with permissions 644.

Restrict access to the file immediately after initialization:

```bash
docker exec step-ca chmod 600 /home/step/secrets/password
```

Verify the permissions:

```bash
docker exec step-ca ls -l /home/step/secrets
```

The CA private keys and password file should have permissions 600.

Automatic initialization may expose generated credentials
in container logs. Treat initialization logs as sensitive
and never publish them or share them without redaction.

### 6.4 Verify the CA

```bash
docker exec step-ca step ca health
```

Expected result:

```text
ok
```

### 6.5 Verify the Root CA fingerprint

```bash
docker exec step-ca step certificate fingerprint /home/step/certs/root_ca.crt
```

Each independently initialized CA should have its own
Root CA fingerprint.

## 7. Persistent Storage

The Docker volume stores the CA runtime data, including:

- Root CA certificate
- Intermediate CA certificate
- CA private keys
- CA configuration
- CA database
- Password file

Container recreation was tested successfully in an isolated
environment. The Root CA fingerprint and hardened secret
file permissions remained unchanged.

Full database recovery and backup restoration have not
yet been tested.

Do not delete the persistent volume unless the entire
CA environment is intentionally being decommissioned.

## 8. Security Measures

- Individual device certificates and private keys.
- One-time onboarding tokens.
- Token expiration enforcement.
- Server-side certificate identity validation.
- Certificate chain validation.
- Passive certificate revocation.
- Restricted private key and password file permissions.
- Localhost-only published CA port.
- Git ignore rules for sensitive runtime files.
- Removal of unnecessary test credentials.

Private keys, passwords, tokens and CA runtime data must
never be committed to the Git repository.

## 9. Implementation Status

| Feature | Status |
|---|---|
| Private Certificate Authority | Completed |
| Root and Intermediate CA | Completed |
| Simulated Device Certificates | Completed |
| One-Time Onboarding Tokens | Tested |
| Token Replay Protection | Tested |
| Expired Token Rejection | Tested |
| Certificate Identity Validation | Tested |
| Certificate Renewal | Tested |
| Passive Certificate Revocation | Tested |
| Secret Cleanup | Completed |
| Isolated Docker Compose Deployment | Tested |
| Root CA Persistence | Tested |
| Final Compose Configuration Deployment | Pending |
| MQTT mTLS Integration | Planned |
| Active Revocation Enforcement | Planned |
| Physical ESP32 Onboarding | Pending Hardware |

## 10. Current Limitations

This implementation is intended for a local laboratory
environment and is not production-ready.

The Root CA private key is currently stored in the
CA container's persistent volume. A production deployment
should use stronger root key isolation.

Passive revocation prevents certificate renewal but does
not immediately invalidate an existing certificate for
all TLS clients.

Active revocation enforcement at the MQTT broker has
not yet been implemented.

Physical ESP32 onboarding and end-to-end communication
have not yet been tested.

The CA is currently exposed only through localhost.
Network accessibility for physical devices will be
configured during later integration phases.

## 11. References

- Smallstep Documentation: https://smallstep.com/docs/
- Docker Documentation: https://docs.docker.com/
- Docker Compose Documentation: https://docs.docker.com/compose/
