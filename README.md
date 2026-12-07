# IoT PKI and Secure Device Onboarding

## Project Overview

Zero-touch sensor fleet: ESP32 sensors obtain certificates automatically from our own Certificate Authority (step-ca), send data over mutual TLS to an MQTT broker (Mosquitto), and display sensor data on a Grafana dashboard.

The project aims to demonstrate secure device onboarding, individual device identities, encrypted communication, and selective certificate revocation.

## Current Status

- Certificate Authority setup completed.
- Certificate creation and revocation tested.
- MQTT broker with mutual TLS implemented.
- Device access control implemented.
- MQTT certificate revocation tested.
- Reproducible installation scripts implemented.
- Physical ESP32 testing and dashboard integration pending.

## Repository Structure

```text
IoT_Project/
|-- ca/
|   |-- docker-compose.yml
|   |-- scripts/
|   |-- templates/
|-- broker/
|   |-- docker-compose.yml
|   |-- mosquitto.conf
|   |-- acl.conf
|   |-- scripts/
|-- dashboard/
|-- docs-and-files/
|   |-- 1_REQUIREMENTS.md
|   |-- 2_CA-SETUP.md
|   |-- 3_REVOCATION.md
|   |-- 4_MQTT-MTLS.md
|   |-- 5_CRL-ENFORCEMENT.md
|-- .gitattributes
|-- .gitignore
|-- README.md
```

## Project Objectives

- Establish a private Public Key Infrastructure (PKI).
- Provide unique cryptographic identities for IoT devices.
- Implement secure token-based device onboarding.
- Establish encrypted MQTT communication using mutual TLS.
- Collect and visualize sensor measurements.
- Prevent unauthorized device access.
- Demonstrate selective certificate revocation.
- Provide reproducible deployment and technical documentation.

## Team

- Nikita
- Danil
- Ali

## Technology Stack

| Component | Technology |
|---|---|
| IoT Hardware | ESP32 |
| Environmental Sensor | BME280 |
| Certificate Authority | Smallstep CA |
| Certificate Management | Smallstep CLI |
| Certificates | X.509 |
| Communication Protocol | MQTT |
| Transport Security | TLS / mTLS |
| MQTT Broker | Eclipse Mosquitto |
| Dashboard | Grafana |
| Containerization | Docker |
| Deployment | Docker Compose |
| Version Control | Git and GitHub |
| Project Management | GitHub Projects and Discord |

## Prerequisites

- Git
- Docker Desktop or Docker Engine
- Docker Compose
- Smallstep CLI
- Windows PowerShell

The current installation scripts have been tested on Windows.

## Installation Guide

Follow the documentation in order:

1. [Requirements and Installation](docs-and-files/1_REQUIREMENTS.md)
2. [Certificate Authority Setup](docs-and-files/2_CA-SETUP.md)
3. [Certificate Revocation](docs-and-files/3_REVOCATION.md)
4. [MQTT Broker and Mutual TLS](docs-and-files/4_MQTT-MTLS.md)
5. [Certificate Revocation Enforcement](docs-and-files/5_CRL-ENFORCEMENT.md)

All certificates and private keys are generated locally during installation.

## References

- [Smallstep Documentation](https://smallstep.com/docs/)
- [Docker Documentation](https://docs.docker.com/)
- [Eclipse Mosquitto](https://mosquitto.org/)
- [Grafana Documentation](https://grafana.com/docs/)
- [ESP-IDF Documentation](https://docs.espressif.com/)
