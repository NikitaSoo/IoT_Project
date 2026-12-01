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

Copy the serial number.

---

## Revoke Certificate

```powershell
step ca revoke <SERIAL_NUMBER>
```

Example:

```powershell
step ca revoke 123456789
```

The CA should confirm that the certificate was successfully revoked.

---

## Result

The certificate file (`revoke-me.crt`) still exists and can be inspected, but it is no longer trusted by the Certificate Authority.

In the final system, a revoked device certificate should no longer be accepted by the MQTT broker.