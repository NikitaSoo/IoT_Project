# Certificate Revocation Enforcement

This guide demonstrates how to block a revoked device while keeping a valid device connected.

## Requirements

Complete step 4 before continuing.

Both test devices must be accepted by the MQTT broker.

Run all commands from the project root.

---

## Revoke a Device Certificate

Revoke the certificate of esp32-002:

```powershell
step ca revoke --cert .\broker\devices\esp32-002.crt --key .\broker\devices\esp32-002.key --reason "Simulated device compromise" --reasonCode 1
```

The CA should confirm that the certificate has been revoked.

---

## Update CRL

Download and verify the updated CRL:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\broker\scripts\update-crl.ps1
```

Expected result:

```text
SUCCESS: CRL downloaded and verified.
```

---

## Restart MQTT Broker

Apply the updated CRL:

```powershell
docker compose -f broker/docker-compose.yml up -d --force-recreate
```

Check that the broker is running:

```powershell
docker ps
```

---

## Test MQTT Connections

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\broker\scripts\test-mqtt.ps1 -Mode AfterRevocation
```

Expected result:

```text
PASS: esp32-001 accepted.
PASS: esp32-002 rejected (revoked).

ALL MQTT TESTS PASSED
```

The revoked device should receive the following TLS error:

```text
OpenSSL Error[0]: error:0A000414:SSL routines::ssl/tls alert certificate revoked
```

---

## Expected Results

| Device | Before Revocation | After Revocation |
|---|---|---|
| esp32-001 | Accepted | Accepted |
| esp32-002 | Accepted | Rejected |

The valid device can continue publishing messages while the revoked device is blocked.

---

## Limitations

- Certificates and the CRL must be refreshed before expiration.
- CRL updates require a broker restart.
- Restarting the broker interrupts existing connections.
- Physical ESP32 testing is pending.
- Full-chain CRL checking is not implemented.

---

## Stop Services

When testing is complete:

```powershell
docker compose -f broker/docker-compose.yml down
docker compose -f ca/docker-compose.yml down
```

The CA data is preserved in its Docker volume.

---

## Grafana dashboard:

[6_GRAFANA-SETUP.md](6_GRAFANA-SETUP.md)
