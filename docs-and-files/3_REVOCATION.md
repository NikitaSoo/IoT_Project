# Certificate Revocation
## Purpose

Certificate revocation allows the Certificate Authority (CA) to mark a certificate as untrusted. This can be used if a device is compromised, lost, or should no longer access the system.

---

## Create Test Certificate

```powershell
step ca certificate revoke-me revoke-me.crt revoke-me.key
```

---

## Check Certificate Serial Number

```powershell
step certificate inspect revoke-me.crt
```

Locate:

```text
Serial Number:
```

Copy the decimal serial number and replace SERIAL_NUMBER in the next command.

---

## Revoke Certificate

```powershell
step ca revoke SERIAL_NUMBER
```

Example:

```powershell
step ca revoke 123456789
```

The CA should confirm that the certificate was successfully revoked.

---

## Result

The certificate file (`revoke-me.crt`) still exists and can be inspected, but the CA will reject certificate renewal requests.

In the final system, a revoked device certificate should no longer be accepted by the MQTT broker.
---

## Test Certificate Renewal

Try to renew the revoked certificate:

```powershell
step ca renew revoke-me.crt revoke-me.key
```

Expected result: The renewal request is rejected.

---

## Next Step

Return to the project root:

```powershell
cd ..
```

Keep the CA running and continue with:

[4_MQTT-MTLS.md](4_MQTT-MTLS.md)
