# MQTT Broker and Mutual TLS

This guide explains how to set up Mosquitto with certificate-based authentication.

## Requirements

Complete steps 1-3 before continuing.

Keep the CA running and run all commands from the project root.

---

## Enable CRL

Enable certificate revocation support:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\ca\scripts\enable-crl.ps1
```

Expected result:

```text
SUCCESS: CRL enabled.
```

---

## Create Broker Certificates

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\broker\scripts\create-certificates.ps1
```

Enter the CA password when prompted.

Expected result:

```text
SUCCESS: MQTT certificates created.
```

---

## Download CRL

Download and verify the Certificate Revocation List:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\broker\scripts\update-crl.ps1
```

Expected result:

```text
SUCCESS: CRL downloaded and verified.
```

---

## Start MQTT Broker

```powershell
docker compose -f broker/docker-compose.yml up -d
```

Verify that the broker is running:

```powershell
docker ps
docker logs mosquitto
```

Expected result:

```text
mosquitto version 2.0.23 running
```

---

## Create Test Devices

Generate two device certificates:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\broker\scripts\create-devices.ps1
```

Enter the CA password when prompted.

Expected result:

```text
SUCCESS: Both device certificates created.
```

---

## Test MQTT Connections

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\broker\scripts\test-mqtt.ps1 -Mode BeforeRevocation
```

Expected result:

```text
PASS: esp32-001 accepted.
PASS: esp32-002 accepted.

ALL MQTT TESTS PASSED
```

Both devices can now connect and publish messages using mutual TLS.

---

## Access Control

Each device can only access its own MQTT topic namespace.

Configuration: `broker/acl.conf`

```text
pattern readwrite iot/%u/#
```

---

## Security Notes

- Certificates and private keys are generated locally.
- Never upload private keys to GitHub.
- Test certificates are valid for 24 hours.
- The broker uses port 8883.

---

## Next Step

Keep both containers running and continue with:

[5_CRL-ENFORCEMENT.md](5_CRL-ENFORCEMENT.md)
