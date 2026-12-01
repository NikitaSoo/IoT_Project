# MQTT Broker and Mutual TLS

## Purpose

Mosquitto provides encrypted MQTT communication and
certificate-based device authentication.

Only devices with valid certificates issued by our CA
can connect to the broker.

---

## System Architecture

```mermaid
flowchart TD
    CA[Smallstep CA]
    ESP[Simulated ESP32]
    MQTT[Mosquitto - mTLS and ACL]
    BAD[Unauthorized Device]
    DB[Database and Grafana]

    CA -->|Client Certificate| ESP
    CA -->|Server Certificate| MQTT
    ESP <-->|mTLS - Port 8883| MQTT
    BAD -.->|Connection Rejected| MQTT
    MQTT -.->|Future Phase| DB

    classDef implemented fill:#163b29,stroke:#27985a,color:#ffffff
    classDef rejected fill:#401d22,stroke:#d64545,color:#ffffff
    classDef future fill:#262626,stroke:#888888,color:#ffffff

    class CA,ESP,MQTT implemented
    class BAD rejected
    class DB future

    linkStyle 3 stroke:#d64545,stroke-width:2px
```
## Start MQTT Broker

```powershell
docker compose -f broker/docker-compose.yml up -d
```

Check container status:

```powershell
docker ps
```

---

## TLS Configuration

File: `broker/mosquitto.conf`

```ini
listener 8883

cafile /mosquitto/certs/root_ca.crt
certfile /mosquitto/certs/mosquitto.crt
keyfile /mosquitto/certs/mosquitto.key

tls_version tlsv1.2
require_certificate true
use_identity_as_username true
allow_anonymous false
```

The broker requires a valid client certificate
and uses its Common Name as the username.

---

## Generate Broker Certificate

```powershell
docker exec step-ca mkdir -p /home/step/broker
```

```powershell
docker exec -it step-ca step ca certificate mosquitto /home/step/broker/mosquitto.crt /home/step/broker/mosquitto.key --san mosquitto --san localhost --san 127.0.0.1 --provisioner admin
```

Copy the broker certificate, private key and root CA
certificate into `broker/certs/`.

This directory is excluded from Git.

The final broker configuration also requires a valid
CRL. See CRL-ENFORCEMENT.md before starting the broker.

---

## Access Control

File: `broker/acl.conf`

```ini
pattern readwrite iot/%u/#
```

Each device can publish and receive messages only
within its own topic namespace.

Example:

```text
iot/esp32-004/temperature
```

---

## Test MQTT Communication

Example using a test client with a valid device
certificate and private key:

```powershell
docker exec mqtt-client mosquitto_pub -h mosquitto -p 8883 --cafile /certs/root_ca.crt --cert /certs/esp32-007.crt --key /certs/esp32-007.key -t "iot/esp32-007/test" -m "Hello IoT" -V mqttv5 -q 1 -d
```

Successful connection:

```text
CONNACK (0)
```

---

## Security Test Results

| Test | Result |
|---|---|
| TLS communication | PASS |
| Mutual TLS authentication | PASS |
| Missing client certificate rejected | PASS |
| Self-signed certificate rejected | PASS |
| Expired certificate rejected | PASS |
| Own topic publishing | PASS |
| Unauthorized topic publishing rejected | PASS |

Tests were performed on 01.12.2026 using simulated
IoT devices.

---

## Limitations

- Certificates require periodic renewal.
- Broker access is currently limited to localhost
  on the host and the Docker network.
- ACL file permission warnings remain.
- Private keys require secure local storage.
- Physical ESP32 integration is pending.