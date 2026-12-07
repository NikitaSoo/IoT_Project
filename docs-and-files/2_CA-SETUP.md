# Certificate Authority Setup

This guide explains how to start the local Certificate Authority (CA) used in the project.

## Requirements

Before starting, install:

- Docker Desktop
- Git
- Smallstep CLI (`step`)

Verify installations:

```powershell
docker --version
docker compose version
step version
```

---

## Start the Certificate Authority

Move to the `ca` folder:

```powershell
cd ca
```

Start the CA (this will run up the docker-compose file we made in /ca folder):

```powershell
docker compose up -d
```

Verify that the container is running:

```powershell
docker ps
```

Expected result:

```text
step-ca    Up
```

---

Wait until the step-ca container shows (healthy) in docker ps.

## Get the CA Password

The CA also generates an administrative password during initialization that you can always search up in the step-ca logs:

```powershell
docker logs step-ca
```

Retrieve it with:

```powershell
docker exec step-ca cat /home/step/secrets/password
```

Keep the password private and never commit it to GitHub.

---

## Get the CA Fingerprint

Retrieve the fingerprint of the root certificate:

```powershell
docker exec step-ca step certificate fingerprint /home/step/certs/root_ca.crt
```

Copy the fingerprint for the next step.

---

## Configure Step CLI Environment

Use a separate local directory for the project CA configuration:

```powershell
$env:STEPPATH = Join-Path $env:LOCALAPPDATA ("IoT-step-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $env:STEPPATH
step path
```

Keep the same PowerShell terminal open throughout guides 2-5.

If you open a new terminal, set STEPPATH to the same directory again.

---

## Bootstrap the Step CLI

Connect the local Step CLI to the CA:

```powershell
step ca bootstrap --ca-url https://localhost:9000 --fingerprint YOUR_FINGERPRINT
```

Replace `YOUR_FINGERPRINT` with the fingerprint obtained in the previous step.

---

## Verify the CA

Check that the CA is responding:

```powershell
step ca health
```

Expected result:

```text
ok
```

---

## Create a Test Certificate

Issue a test certificate:

```powershell
step ca certificate test-device test-device.crt test-device.key
```

When prompted, enter the administrative password.

After successful execution:

```text
test-device.crt
test-device.key
```

will be created.

---

## Inspect the Certificate

View certificate details:

```powershell
step certificate inspect test-device.crt
```

This should show:

- Issuer
- Subject
- Serial Number
- Validity Period
- Signature Algorithm

---

## Keep the CA Running

Keep the CA running for the next steps.

---

## Security Notes

Never commit the following items to GitHub:

```text
*.key
secrets/
password files
CA private keys
```

## Next Step

[3_REVOCATION.md](3_REVOCATION.md)
