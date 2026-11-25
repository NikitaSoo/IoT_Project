
# PKI Security Testing

## 1. Purpose

The purpose of this document is to record the security
tests performed during Phase 1 of the IoT PKI and Secure
Device Onboarding project.

The tests verify certificate management, device identity,
onboarding token security, passive certificate revocation,
and protection of sensitive runtime data.

## 2. Test Environment

| Component | Configuration |
|---|---|
| Test date | 2026-11-25 |
| Operating system | Windows 11 |
| Containerization | Docker Desktop / WSL 2 |
| Certificate Authority | Smallstep CA 0.30.2 |
| Certificate Management | Smallstep CLI 0.30.2 |
| CA endpoint | https://localhost:9000 |
| Certificate algorithm | ECDSA P-256 |
| Persistent volume | step-secure |
| Test devices | Simulated ESP32 identities |

No physical IoT components were required for these tests.

## 3. Test Summary

| Test ID | Security Test | Result |
|---|---|---|
| PKI-001 | Unique device public keys | PASS |
| PKI-002 | Certificate and private key matching | PASS |
| PKI-003 | Untrusted certificate rejection | PASS |
| PKI-004 | Expired onboarding token rejection | PASS |
| PKI-005 | Token identity binding | PASS |
| PKI-006 | Passive certificate revocation | PASS |
| PKI-007 | Secret cleanup | PASS |

Additional tests included certificate chain validation,
one-time token replay protection, certificate renewal,
isolated Docker Compose deployment, and persistent storage
verification.

## 4. PKI-001 – Unique Device Public Keys

### Objective

Verify that each simulated IoT device has its own
cryptographic identity.

### Method

Three simulated device identities were created:

- esp32-001
- esp32-002
- esp32-003

Certificate fingerprints and public key fingerprints
were compared.

### Expected Result

Each device must have a unique certificate and public key.

### Actual Result

All three devices had different certificate fingerprints
and different public key fingerprints.

Result: PASS

## 5. PKI-002 – Certificate and Private Key Matching

### Objective

Verify that each device certificate corresponds to its
associated private key.

### Method

Public keys derived from the certificates were compared
with public keys derived from their corresponding
private keys.

### Expected Result

Each certificate must match its associated private key.

### Actual Result

All three device certificate and private key pairs matched.

Result: PASS

## 6. PKI-003 – Untrusted Certificate Rejection

### Objective

Verify that a certificate issued outside the trusted
PKI cannot pass certificate chain validation.

### Method

A self-signed certificate was generated for an
unauthorized simulated device.

The certificate was verified against the IoT Lab
Root CA certificate.

A trusted device certificate was also verified as
a positive control.

### Expected Result

- Trusted certificate: accepted.
- Unauthorized certificate: rejected.

### Actual Result

- Trusted certificate verification: exit code 0.
- Unauthorized certificate verification: exit code 1.
- Rejection reason: unknown certificate authority.

Result: PASS

This test verifies certificate chain validation.
MQTT broker authentication has not yet been tested.

## 7. PKI-004 – Expired Onboarding Token Rejection

### Objective

Verify that expired onboarding tokens cannot be used
to obtain device certificates.

### Method

An onboarding token with a validity period of one
minute was generated.

The certificate enrollment attempt was performed
after the token had expired.

### Expected Result

The enrollment request must be rejected.

No certificate or private key output files should
be created by the failed enrollment attempt.

### Actual Result

- Enrollment attempt: rejected.
- Exit code: 1.
- CA rejection reason: token is expired.
- No certificate or private key output files were created.

Result: PASS

## 8. PKI-005 – Token Identity Binding

### Objective

Verify that an onboarding token authorized for one
device cannot be used to obtain a certificate for
a different device identity.

### Method

An onboarding token was generated for esp32-004.

Certificate enrollment was attempted using the
unauthorized identity esp32-999.

Both client-side validation and direct server-side
API validation were tested.

A certificate signing request containing the
unauthorized identity was submitted directly to
the CA signing endpoint.

### Expected Result

The CA must reject the unauthorized identity even
when client-side validation is bypassed.

### Actual Result

- Client-side validation: rejected.
- Server-side API validation: rejected.
- HTTP response status: 403 Forbidden.
- Rejection reason: invalid certificate common name.

Authorized identity: esp32-004

Requested identity: esp32-999

Result: PASS

## 9. PKI-006 – Passive Certificate Revocation

### Objective

Verify that a revoked certificate cannot be renewed
and that revocation does not prevent unrelated
devices from renewing their certificates.

### Method

The certificate belonging to esp32-003 was successfully
renewed before revocation.

The original certificate was then revoked using
certificate-based authentication.

A renewal request was submitted using the revoked
certificate.

The certificate belonging to esp32-001 was renewed
as a positive control.

The additional certificate created during baseline
renewal testing was also revoked and tested.

### Actual Results

| Operation | Exit Code | Result |
|---|---|---|
| Renewal before revocation | 0 | PASS |
| Original certificate revocation | 0 | PASS |
| Renewal after revocation | 1 | PASS |
| Unaffected device renewal | 0 | PASS |
| Baseline certificate revocation | 0 | PASS |
| Baseline certificate renewal after revocation | 1 | PASS |

The CA logs confirmed the rejection reason:

    certificate has been revoked

The CA remained operational throughout the tests.

Result: PASS

### Limitation

Passive revocation prevents certificate renewal.

It does not immediately invalidate an existing
certificate for all TLS clients.

Active revocation enforcement, MQTT connection
rejection, and existing connection termination
must be tested during later integration phases.

## 10. PKI-007 – Secret Cleanup

### Objective

Remove unnecessary test credentials and verify that
required CA secrets remain protected.

### Method

Temporary files were identified and reviewed before
deletion.

The following files were removed:

- Six onboarding token files.
- One temporary API response file.
- One temporary CSR private key.
- One revoked device private key.

Required CA secrets and trusted device private keys
were preserved.

### Actual Result

- Remaining token files: 0.
- Remaining temporary JSON files: 0.
- CA private key permissions: 600.
- CA password file permissions: 600.
- Trusted device certificate verification: successful.
- CA health check: successful.
- No sensitive files observed in the current Git index.

Result: PASS

Git history has not yet been fully audited.

## 11. Additional Test – Token Replay Protection

### Objective

Verify that an onboarding token cannot be reused
after successful certificate enrollment.

### Method

A valid one-time onboarding token was used to
obtain a certificate for esp32-003.

The same token was then submitted again.

### Actual Result

- First enrollment: successful.
- First enrollment exit code: 0.
- Second enrollment: rejected.
- Second enrollment exit code: 1.
- CA rejection reason: token already used.
- No additional certificate or private key output
  files were created.

Result: PASS

## 12. Additional Test – Docker Compose Deployment

### Objective

Verify that an independent CA environment can be
initialized using Docker Compose.

### Method

A temporary CA environment was created using a
separate container, network, port, and Docker volume.

The original CA remained operational throughout
the deployment test.

### Actual Result

- Independent CA initialization: successful.
- Test CA health check: successful.
- Original CA health check: successful.
- Root CA fingerprints: different.
- Required PKI files: generated successfully.

Result: PASS

### Security Finding

The automatically generated password file initially
had permissions 644.

The permissions were corrected to 600.

This hardening step must be included in the
deployment instructions.

## 13. Additional Test – Persistent Storage

### Objective

Verify that the CA identity and hardened secret file
permissions survive container recreation.

### Method

The test CA Root CA fingerprint was recorded before
container recreation.

The test container was recreated while preserving
its Docker volume.

The Root CA fingerprint and secret file permissions
were checked again.

### Actual Result

- Container recreation: successful.
- Root CA fingerprint: unchanged.
- Secret file permissions: unchanged at 600.
- CA health check: successful.
- Original CA health check: successful.

Result: PASS

The temporary test environment was removed after
successful testing.

Full database recovery and backup restoration have
not yet been tested.

## 14. Remaining Security Work

- Final deployment verification of the published
  Docker Compose configuration.
- Git history security review.
- Legacy CA environment review.
- MQTT broker mutual TLS authentication.
- MQTT rejection of unauthorized devices.
- Active certificate revocation enforcement.
- Physical ESP32 secure onboarding.
- Secure private key storage on physical devices.
- End-to-end security testing.
- CA backup and recovery testing.

## 15. Conclusion

All seven defined Phase 1 PKI security test
categories passed in the local laboratory environment.

The results demonstrate that the implemented CA
supports individual device identities, certificate
validation, secure token-based enrollment, certificate
renewal, and passive certificate revocation.

Additional testing confirmed that an independent CA
can be initialized using Docker Compose and that its
Root CA identity and hardened secret file permissions
survive container recreation.

These results establish the PKI foundation for
the next project phase: MQTT mutual TLS integration.

The implementation is a laboratory prototype and
must not be considered production-ready.
