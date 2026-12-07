$ErrorActionPreference = "Stop"

$BrokerDir = Split-Path -Parent $PSScriptRoot
$CertDir = Join-Path $BrokerDir "certs"

function Invoke-Docker {
    & docker @args

    if ($LASTEXITCODE -ne 0) {
        throw "Docker command failed: $args"
    }
}

New-Item -ItemType Directory -Force -Path $CertDir | Out-Null

$Mount = "${CertDir}:/certs"

Write-Host "[1/4] Downloading CRL..."

Invoke-Docker exec step-ca curl `
    --fail --silent --show-error `
    --cacert /home/step/certs/root_ca.crt `
    -o /tmp/crl.der `
    https://localhost:9000/crl

Invoke-Docker cp step-ca:/tmp/crl.der (Join-Path $CertDir "crl.der")

Write-Host "[2/4] Copying intermediate CA certificate..."

Invoke-Docker cp `
    step-ca:/home/step/certs/intermediate_ca.crt `
    (Join-Path $CertDir "intermediate_ca.crt")

Write-Host "[3/4] Converting and verifying CRL..."

Invoke-Docker run --rm -v $Mount alpine:3.22 sh -c 'set -e; apk add --no-cache openssl; openssl crl -inform DER -in /certs/crl.der -outform PEM -out /certs/crl.pem.tmp; openssl crl -in /certs/crl.pem.tmp -CAfile /certs/intermediate_ca.crt -verify -noout; openssl crl -in /certs/crl.pem.tmp -noout -lastupdate -nextupdate; mv /certs/crl.pem.tmp /certs/crl.pem'

Write-Host "[4/4] CRL ready."

Write-Host "SUCCESS: CRL downloaded and verified." -ForegroundColor Green
