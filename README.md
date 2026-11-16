# IoT PKI and Secure Device Onboarding

Zero-touch sensor fleet: ESP32 sensors get certificates automatically
from our own CA (step-ca), send data over mutual TLS to an MQTT broker
(Mosquitto), and show it on a Grafana dashboard. Revoking a device's
certificate cuts it off.

Team: Nikita, Danil, Ali

## Structure
- `ca/` - certificate authority (step-ca)
- `broker/` - MQTT broker (Mosquitto)
- `dashboard/` - Grafana and database
- `docs-and-file/` - Files and possible docs