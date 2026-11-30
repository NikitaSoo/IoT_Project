
# IoT PKI and Secure Device Onboarding

## Project Overview

Zero-touch sensor fleet: ESP32 sensors obtain certificates automatically from our own Certificate Authority (step-ca), send data over mutual TLS to an MQTT broker (Mosquitto), and display sensor data on a Grafana dashboard.

The project aims to demonstrate secure device onboarding, individual device identities, encrypted communication, and selective certificate revocation.

The final system should prevent unauthorized devices from accessing the MQTT infrastructure and allow compromised devices to be disconnected through certificate revocation.

Note: The ESP32 devices are not yet available. Current development focuses on setting up and testing the Certificate Authority (step-ca), certificate management workflows, and project infrastructure. Device onboarding, MQTT integration, and hardware-based testing will be implemented after the hardware is received.

## Repository Structure

```text
IoT_Project/
├── ca/
│   ├── docker-compose.yml
├── broker/
├── dashboard/
├── docs-and-file/
│   ├── REQUIREMENTS.md
│   ├── CA-SETUP.md
├── .gitignore
└── README.md
```
- `ca/` - Certificate Authority
- `broker/` - MQTT broker configuration
- `dashboard/` - Grafana and database integration
- `docs-and-file/` - Additional project files and documentation.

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
| Certificate Authority | Smallstep CA|
| Certificate Management | Smallstep CLI|
| Certificates | X.509 |
| Communication Protocol | MQTT |
| Transport Security | TLS / mTLS |
| MQTT Broker | Eclipse Mosquitto |
| Dashboard | Grafana |
| Containerization | Docker |
| Deployment | Docker Compose |
| Version Control | Git and GitHub |
| Project Management | GitHub Projects and Discord|

## Prerequisites

- Git and some kind of code editor
- Docker Engine or Docker Desktop
- Docker Compose
- Terminal environment

Windows developers may use Docker Desktop with WSL 2.

## References

- [Smallstep Documentation](https://smallstep.com/docs/)
- [Docker Documentation](https://docs.docker.com/)
- [Eclipse Mosquitto](https://mosquitto.org/)
- [Grafana Documentation](https://grafana.com/docs/)
- [ESP-IDF Documentation](https://docs.espressif.com/)

## Continue Here:

When you have read all of this information you can start with the requirements file:

➡️ [Requirements and Installation](docs-and-files/REQUIREMENTS.md)