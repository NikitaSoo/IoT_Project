# Certificate Revocation Enforcement

## Purpose

The Certificate Revocation List (CRL) allows Mosquitto
to reject revoked device certificates while allowing
valid devices to continue connecting.

---

## Revocation Architecture

```mermaid
flowchart TD
    CA[Smallstep CA]
    CRL[Updated Certificate Revocation List]
    MQTT[Mosquitto - CRL Validation]
    D6[esp32-006 - Revoked Certificate]
    D7[esp32-007 - Valid Certificate]

    CA -->|Generate CRL| CRL
    CRL -->|Manual Update and Broker Restart| MQTT
    D6 -.->|Connection Denied| MQTT
    D7 -->|Connection Allowed| MQTT

    classDef valid fill:#163b29,stroke:#27985a,color:#ffffff
    classDef revoked fill:#401d22,stroke:#d64545,color:#ffffff
    classDef crl fill:#182d48,stroke:#548cf5,color:#ffffff

    class CA,MQTT,D7 valid
    class D6 revoked
    class CRL crl

    linkStyle 2 stroke:#d64545,stroke-width:2px
    linkStyle 3 stroke:#27985a,stroke-width:2px
```

## Enable CRL in Smallstep CA

Add the following section to `/home/step/config/ca.json`:

```json
"crl": {
    "enabled": true,
    "generateOnRevoke": true
}
```

Restart the CA:

```powershell
docker restart step-ca
docker exec step-ca step ca health
```

---

## Certificate Template

Create `/home/step/templates/x509/leaf-crl.tpl`:

```json
{
    "subject": {{ toJson .Subject }},
    "sans": {{ toJson .SANs }},
    {{- if typeIs "*rsa.PublicKey" .Insecure.CR.PublicKey }}
    "keyUsage": ["keyEncipherment", "digitalSignature"],
    {{- else }}
    "keyUsage": ["digitalSignature"],
    {{- end }}
    "extKeyUsage": ["serverAuth", "clientAuth"],
    "crlDistributionPoints": ["https://localhost/1.0/crl"]
}
```

Configure the admin provisioner to use this template:

```sh
jq '(.authority.provisioners[] | select(.name == "admin").options.x509.templateFile) = "/home/step/templates/x509/leaf-crl.tpl"' ca.json > ca.json.tmp && mv ca.json.tmp ca.json
```

Run inside `/home/step/config` after backing up
`ca.json`, using `umask 077`.

Restart the CA and issue new device certificates.

Existing certificates without a matching CRL
Distribution Point must be reissued.

---

## Download CRL

```powershell
docker exec step-ca curl --fail --silent --show-error --cacert /home/step/certs/root_ca.crt -o /home/step/broker/crl.der https://localhost:9000/crl
```

---

## Convert CRL to PEM

Create an OpenSSL utility container:

```powershell
docker run -d --name crl-tools alpine:3.22 sleep infinity
docker exec crl-tools apk add --no-cache openssl
```

Copy the CRL and intermediate CA certificate:

```powershell
docker cp step-ca:/home/step/broker/crl.der ./broker/certs/crl.der
docker cp ./broker/certs/crl.der crl-tools:/tmp/crl.der
docker cp step-ca:/home/step/certs/intermediate_ca.crt ./broker/certs/intermediate_ca.crt
docker cp ./broker/certs/intermediate_ca.crt crl-tools:/tmp/intermediate_ca.crt
```

Convert and verify:

```powershell
docker exec crl-tools openssl crl -inform DER -in /tmp/crl.der -outform PEM -out /tmp/crl.pem
docker exec crl-tools openssl crl -in /tmp/crl.pem -CAfile /tmp/intermediate_ca.crt -verify -noout
```

Expected result:

```text
verify OK
```

Copy the verified CRL:

```powershell
docker cp crl-tools:/tmp/crl.pem ./broker/certs/crl.pem
```

---

## Mosquitto Configuration

File: `broker/mosquitto.conf`

```ini
crlfile /mosquitto/certs/crl.pem
```

Restart the broker:

```powershell
docker compose -f broker/docker-compose.yml up -d --force-recreate
```

---

## Revoke Device Certificate

```powershell
docker exec step-ca step ca revoke --cert /home/step/devices/esp32-006/esp32-006.crt --key /home/step/devices/esp32-006/esp32-006.key --reason "Simulated device compromise" --reasonCode 1
```

Download, convert and verify the updated CRL again.
Copy it to the broker and recreate the container.

---

## Test Results

| Device | Certificate | Connection |
|---|---|---|
| esp32-006 | Revoked | DENIED |
| esp32-007 | Valid | ALLOWED |

Revoked device response:

```text
SSL routines::ssl/tls alert certificate revoked
```

Valid device response:

```text
CONNACK (0)
PUBACK (RC:16)
```

RC:16 means the publication was accepted,
but no matching subscribers were present.

Selective certificate revocation was successfully
tested on 01.12.2026.

---

## Limitations

- CRL synchronization is currently manual.
- The CRL must be refreshed before expiration.
- Broker recreation interrupts existing connections.
- Live session revocation without a restart is not tested.
- The CRL Distribution Point is lab-specific.
- Full-chain CRL checking is not implemented.
- Certificates and private keys must not be committed.