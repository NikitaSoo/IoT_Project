
# Certificate Management Guide

## 1. Overview

This guide describes how to manage device certificates
using Smallstep CA in the IoT PKI laboratory environment.

The certificate lifecycle includes:

1. Device identity assignment.
2. Private key generation.
3. Certificate enrollment.
4. Certificate validation.
5. Certificate renewal.
6. Certificate revocation.
7. Credential cleanup.

All commands in this guide assume that the Smallstep CA
container is running and named step-ca.

The examples use simulated devices and are intended
for laboratory testing only.

## 2. Verify CA Availability

Before performing certificate management operations,
verify that the CA is operational:

```bash
docker exec step-ca step ca health
```

Expected result:

```text
ok
```

## 3. Device Identity Naming

Each device must have a unique identity.

The following naming convention is used:

- esp32-001
- esp32-002
- esp32-003

Additional devices should receive unique identifiers.

Each device must have its own private key and certificate.

Never reuse private keys across different devices.

The examples below use esp32-010 to avoid modifying
the existing Phase 1 test devices.

## 4. Manual Certificate Enrollment

Create a directory for the new simulated device:

```bash
docker exec step-ca mkdir -p /home/step/devices/esp32-010
```

Issue a certificate using the admin provisioner:

```bash
docker exec -it step-ca step ca certificate esp32-010 /home/step/devices/esp32-010/esp32-010.crt /home/step/devices/esp32-010/esp32-010.key --provisioner admin
```

Enter the provisioner password when prompted.

The provisioner password must not be included in
commands, documentation, Git commits or shared messages.

Expected output files:

- esp32-010.crt
- esp32-010.key

The certificate represents the device identity.

The private key proves possession of that identity
and must remain confidential.

## 5. Token-Based Certificate Enrollment

Token-based enrollment is intended to support secure
device onboarding.

The onboarding token authorizes certificate issuance
for a specific device identity.

### 5.1 Enter the CA container

```bash
docker exec -it step-ca sh
```

### 5.2 Prepare the device directory

The following commands are executed inside the container:

```bash
umask 077
mkdir -p /home/step/devices/esp32-011
cd /home/step/devices/esp32-011
```

### 5.3 Generate an onboarding token

```bash
step ca token esp32-011 --provisioner admin --not-after 5m > onboarding.token
```

Enter the provisioner password when prompted.

The token must be treated as a temporary credential.

Do not print or share the token.

### 5.4 Enroll the device

```bash
step ca certificate esp32-011 esp32-011.crt esp32-011.key --token "$(cat onboarding.token)"
```

After successful enrollment, remove the token file:

```bash
rm -f onboarding.token
```

Exit the container:

```bash
exit
```

### 5.5 Token Security

The following token security properties were verified
during Phase 1:

- Successful enrollment using a valid token.
- Rejection of previously used tokens.
- Rejection of expired tokens.
- Rejection of unauthorized device identities.
- Server-side identity validation.

Tokens must be short-lived and must not be stored
longer than necessary.

The laboratory command passes the token as a process
argument. This is not recommended for production
onboarding because process arguments may be observable.

## 6. Certificate Inspection

Inspect the certificate metadata:

```bash
docker exec step-ca step certificate inspect /home/step/devices/esp32-010/esp32-010.crt --short
```

The output includes:

- Certificate subject.
- Certificate issuer.
- Certificate serial number.
- Cryptographic algorithm.
- Provisioner information.
- Validity period.

Verify that the certificate subject matches the
intended device identity.

## 7. Certificate Chain Validation

Verify the device certificate against the trusted
Root CA certificate:

```bash
docker exec step-ca step certificate verify /home/step/devices/esp32-010/esp32-010.crt --roots /home/step/certs/root_ca.crt
```

Expected exit code:

```text
0
```

An untrusted, expired or otherwise invalid certificate
should fail the relevant validation checks.

Certificate chain validation alone does not prove
that a certificate has not been passively revoked.

## 8. Certificate Fingerprint

Retrieve the certificate fingerprint:

```bash
docker exec step-ca step certificate fingerprint /home/step/devices/esp32-010/esp32-010.crt
```

Certificate fingerprints can be used to identify
specific certificates and compare issued certificates.

Different certificates should have different fingerprints.

Certificate fingerprints are not secret information.

## 9. Private Key Protection

Restrict the device private key permissions:

```bash
docker exec step-ca chmod 600 /home/step/devices/esp32-010/esp32-010.key
```

Verify the file permissions:

```bash
docker exec step-ca ls -l /home/step/devices/esp32-010
```

Private keys must never be:

- Committed to Git.
- Shared through email or messaging platforms.
- Included in screenshots or documentation.
- Reused across different device identities.

Production devices should generate and protect their
private keys locally.

The current laboratory implementation generates
device private keys inside the CA container.

## 10. Certificate Renewal

Device certificates have a limited validity period.

The certificates issued during Phase 1 had a lifetime
of approximately 24 hours.

Renew a certificate without overwriting the original:

```bash
docker exec step-ca step ca renew /home/step/devices/esp32-010/esp32-010.crt /home/step/devices/esp32-010/esp32-010.key --out /home/step/devices/esp32-010/renewed.crt
```

Verify the renewed certificate:

```bash
docker exec step-ca step certificate inspect /home/step/devices/esp32-010/renewed.crt --short
```

The renewed certificate has a new serial number
and validity period.

Renewal normally retains the existing private key.

Certificate renewal must not be confused with
private key rotation.

If a private key is compromised, generate a new
key pair and revoke all affected certificates.

## 11. Certificate Revocation

Revocation can be used when a certificate should
no longer be eligible for renewal.

Possible reasons include:

- Suspected private key compromise.
- Device decommissioning.
- Unauthorized device usage.
- Replacement of an existing certificate.

### 11.1 Revoke a certificate

The following command is destructive to the
certificate's renewal eligibility.

Only use it on a designated test certificate:

```bash
docker exec step-ca step ca revoke --cert /home/step/devices/esp32-010/esp32-010.crt --key /home/step/devices/esp32-010/esp32-010.key --reason "Laboratory revocation test" --reasonCode 0
```

Expected result:

The CA confirms that the certificate serial number
has been revoked.

### 11.2 Verify revocation

Attempt to renew the revoked certificate:

```bash
docker exec step-ca step ca renew /home/step/devices/esp32-010/esp32-010.crt /home/step/devices/esp32-010/esp32-010.key --out /home/step/devices/esp32-010/revoked-renewal.crt
```

Expected result:

- Certificate renewal is rejected.
- Exit code is non-zero.
- The CA logs identify the certificate as revoked.

### 11.3 Revoke additional certificates

Revocation applies to individual certificate serial
numbers rather than an entire device identity.

If a device has multiple certificates associated with
the same compromised private key, each affected
certificate must be handled separately.

For example, if renewed.crt was created during
the renewal test, revoke it separately:

```bash
docker exec step-ca step ca revoke --cert /home/step/devices/esp32-010/renewed.crt --key /home/step/devices/esp32-010/esp32-010.key --reason "Laboratory revocation cleanup" --reasonCode 0
```

### 11.4 Passive Revocation Limitation

The current implementation uses passive revocation.

Passive revocation prevents certificate renewal but
does not immediately invalidate an existing certificate
for every TLS client.

Active revocation enforcement must be implemented
and tested during MQTT integration.

## 12. Credential Cleanup

Remove unnecessary temporary credentials after testing.

Before deleting files, verify that they are no longer
required by an active device or service.

Used and expired onboarding tokens should be removed.

Private keys belonging to decommissioned laboratory
devices should be removed when no longer required.

Revoked public certificates may be retained as
non-secret test evidence.

Do not delete CA private keys, the CA database,
or required runtime configuration files.

File deletion does not guarantee secure physical
erasure from the underlying storage media.

## 13. Certificate Lifecycle Summary

| Stage | Purpose |
|---|---|
| Identity assignment | Identify the device |
| Key generation | Establish cryptographic identity |
| Enrollment | Obtain a trusted certificate |
| Validation | Verify certificate trust |
| Renewal | Extend certificate usability |
| Revocation | Prevent further renewal |
| Cleanup | Remove unnecessary credentials |

## 14. Git Security

Never commit the following:

- CA private keys.
- Device private keys.
- Onboarding tokens.
- Provisioner passwords.
- Password files.
- CA runtime databases.
- Sensitive initialization logs.
- Unreviewed runtime configuration files.

The repository contains Git ignore rules intended
to reduce accidental credential exposure.

Git ignore rules are not a security boundary.

Always review staged changes before committing
or pushing files.

## 15. Current Implementation Limitations

The current certificate management implementation
is a local laboratory prototype.

The following features require additional work:

- Automatic physical ESP32 enrollment.
- Device-side private key generation and storage.
- Automated certificate renewal.
- MQTT mutual TLS authentication.
- Active certificate revocation enforcement.
- Device-level authorization policies.
- Production-grade CA key isolation.
- CA backup and disaster recovery.
- End-to-end security validation.

## 16. Related Documentation

- [PKI Overview and Deployment](README.md)
- [PKI Security Testing](SECURITY_TESTS.md)
- [Smallstep Documentation](https://smallstep.com/docs/)
